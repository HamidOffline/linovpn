import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

class WindowsNativeBridge {
  WindowsNativeBridge._();

  static final WindowsNativeBridge instance = WindowsNativeBridge._();
  final HttpClient _http = HttpClient()
    ..connectionTimeout = const Duration(seconds: 3)
    ..findProxy = (_) => 'DIRECT';
  final List<String> _recentLogs = <String>[];
  Process? _process;
  String? _baseUrl;
  Directory? _runtimeDirectory;
  bool _testing = false;
  bool _autoConnectStarted = false;
  bool _manualDisconnect = false;
  bool _recovering = false;
  bool _lastCoreRunning = false;
  DateTime? _lastHealthCheck;
  DateTime? _lastRecovery;
  DateTime? _suppressFailoverUntil;
  String _lastProfileId = '';
  String _lastProfileName = '';
  String _lastRuntimeState = 'stopped';
  Object? _lastTraffic;
  String? _sessionToken;
  Future<void>? _starting;

  Future<Map<String, Object?>> invoke(
    String method, [
    Map<String, Object?> arguments = const {},
  ]) async {
    try {
      await _ensureStarted();
      switch (method) {
        case 'getCapabilities':
          final status = await _request('GET', '/api/status');
          return <String, Object?>{
            'ok': status['ok'] == true,
            'platform': 'windows',
            'nativeEngine': 'v2rayN ServiceLib WebAPI',
            'capabilities': (status['data'] as Map?)?['capabilities'],
            'reason': status['reason'],
          };
        case 'getStatus':
          final response = await _request('GET', '/api/status');
          if (response['ok'] != true) {
            return <String, Object?>{
              'ok': false,
              'running': _lastCoreRunning,
              'testing': _testing,
              'selectedGuid': _lastProfileId,
              'selectedName': _lastProfileName,
              'status': _lastRuntimeState,
              'traffic': _lastTraffic,
              'reason': response['reason'],
              'message': response['message'],
            };
          }
          final data = response['data'] as Map? ?? const {};
          final running = data['coreRunning'] == true;
          final profileId = data['currentProfileId']?.toString() ?? '';
          final now = DateTime.now();
          if (_lastCoreRunning && !running && !_manualDisconnect
              && (_suppressFailoverUntil == null || now.isAfter(_suppressFailoverUntil!))) {
            unawaited(_recoverUnexpectedStop());
          }
          _lastCoreRunning = running;
          _lastProfileId = profileId;
          _lastProfileName = data['currentProfileName']?.toString() ?? '';
          _lastRuntimeState = data['runtimeState']?.toString() ?? 'stopped';
          _lastTraffic = data['traffic'];
          if (running && profileId.isNotEmpty && !_testing && !_manualDisconnect && !_recovering
              && (_suppressFailoverUntil == null || now.isAfter(_suppressFailoverUntil!))
              && (_lastHealthCheck == null || now.difference(_lastHealthCheck!) >= const Duration(seconds: 45))) {
            _lastHealthCheck = now;
            unawaited(_checkActiveProfile(profileId));
          }
          return <String, Object?>{
            'ok': true,
            'running': running,
            'testing': _testing,
            'selectedGuid': _lastProfileId,
            'selectedName': _lastProfileName,
            'status': _lastRuntimeState,
            'traffic': _lastTraffic,
          };
        case 'getServers':
          final response = await _request('GET', '/api/profiles?subscriptionId=');
          final profiles = response['data'] as List? ?? const [];
          return <String, Object?>{
            'ok': response['ok'] == true,
            'servers': profiles.whereType<Map>().map((profile) => <String, Object?>{
              'guid': profile['indexId'],
              'name': profile['remarks'],
              'type': profile['protocol'],
              'server': profile['address'],
              'port': profile['port'],
              'delay': profile['delay'],
            }).toList(),
            'reason': response['reason'],
          };
        case 'getSubscriptions':
          final response = await _request('GET', '/api/subscriptions');
          if (response['ok'] != true) return <String, Object?>{'ok': false, 'reason': response['reason']};
          final profileResponse = await _request('GET', '/api/profiles?subscriptionId=');
          final profiles = (profileResponse['data'] as List? ?? const []).whereType<Map>().toList();
          final subscriptions = (response['data'] as List? ?? const []).whereType<Map>().map((item) {
            final id = item['id']?.toString() ?? '';
            final count = profiles.where((profile) => profile['subscriptionId']?.toString() == id).length;
            return <String, Object?>{
              'id': id,
              'name': item['remarks'],
              'url': item['url'],
              'enabled': item['enabled'],
              'serverCount': count,
            };
          }).toList();
          return <String, Object?>{'ok': true, 'subscriptions': subscriptions};
        case 'addSubscription':
          final url = arguments['url']?.toString() ?? '';
          final added = await _request('POST', '/api/subscriptions', body: <String, Object?>{
            'remarks': 'LinoVPN',
            'url': url,
            'enabled': true,
            'autoUpdateInterval': 60,
          });
          if (added['ok'] != true) return added;
          final item = added['data'] as Map? ?? const {};
          final id = item['id']?.toString() ?? '';
          var serverCount = 0;
          if (id.isNotEmpty) {
            await _request('POST', '/api/subscriptions/' + Uri.encodeComponent(id) + '/update?useProxy=false');
            for (var attempt = 0; attempt < 30; attempt++) {
              await Future<void>.delayed(const Duration(seconds: 1));
              final profiles = await _request('GET', '/api/profiles?subscriptionId=' + Uri.encodeQueryComponent(id));
              serverCount = (profiles['data'] as List? ?? const []).length;
              if (serverCount > 0) break;
            }
          }
          var connected = false;
          if (serverCount > 0) {
            _manualDisconnect = false;
            _testing = true;
            try {
              final connection = await _smartConnect();
              connected = connection['ok'] == true;
            } finally {
              _testing = false;
            }
          }
          return <String, Object?>{
            'ok': true,
            'subscriptionId': id,
            'serverCount': serverCount,
            'connected': connected,
            'message': serverCount > 0 ? 'اشتراک دریافت شد؛ تست و اتصال هوشمند اجرا شد.' : 'اشتراک ذخیره شد؛ هنوز سروری از آن دریافت نشده است.',
          };
        case 'refreshSubscriptions':
          final response = await _request('GET', '/api/subscriptions');
          if (response['ok'] != true) return response;
          final subscriptions = response['data'] as List? ?? const [];
          var started = 0;
          for (final item in subscriptions.whereType<Map>()) {
            if (item['enabled'] != true) continue;
            final id = item['id']?.toString() ?? '';
            if (id.isEmpty) continue;
            final update = await _request('POST', '/api/subscriptions/' + Uri.encodeComponent(id) + '/update?useProxy=false');
            if (update['ok'] == true) started++;
          }
          if (started > 0 && !_manualDisconnect) {
            final status = await _request('GET', '/api/status');
            final running = ((status['data'] as Map?) ?? const {})['coreRunning'] == true;
            if (status['ok'] == true && !running) {
              _testing = true;
              try {
                await _smartConnect();
              } finally {
                _testing = false;
              }
            }
          }
          return <String, Object?>{'ok': true, 'started': started};
        case 'selectServer':
          final id = arguments['guid']?.toString() ?? '';
          if (id.isEmpty) return <String, Object?>{'ok': false, 'reason': 'profile_id_required'};
          final status = await _request('GET', '/api/status');
          if (status['ok'] != true) return status;
          final wasRunning = (status['data'] as Map? ?? const {})['coreRunning'] == true;
          final selected = await _request('POST', '/api/profiles/' + Uri.encodeComponent(id) + '/select');
          if (selected['ok'] != true || !wasRunning) return selected;
          _suppressFailoverUntil = DateTime.now().add(const Duration(seconds: 15));
          final restarted = await _request('POST', '/api/core/restart');
          if (restarted['ok'] == true) return selected;
          return <String, Object?>{
            'ok': false,
            'reason': restarted['reason'] ?? 'core_restart_failed',
            'message': restarted['message'] ?? 'The selected server was saved, but the running tunnel could not restart.',
            'selectedGuid': id,
          };
        case 'connect':
          _manualDisconnect = false;
          final status = await _request('GET', '/api/status');
          if (status['ok'] != true) return status;
          final data = status['data'] as Map? ?? const {};
          if ((data['currentProfileId']?.toString() ?? '').isEmpty) {
            final profiles = await _request('GET', '/api/profiles?subscriptionId=');
            final items = profiles['data'] as List? ?? const [];
            if (items.isEmpty) return <String, Object?>{'ok': false, 'reason': 'no_profiles'};
            final first = items.first as Map;
            final id = first['indexId']?.toString() ?? '';
            final selected = await _request('POST', '/api/profiles/' + Uri.encodeComponent(id) + '/select');
            if (selected['ok'] != true) return selected;
          }
          return await _request('POST', '/api/core/start');
        case 'disconnect':
          _manualDisconnect = true;
          _testing = false;
          await _request('DELETE', '/api/speedtests');
          await _request('POST', '/api/latency/stop');
          return await _request('POST', '/api/core/stop');
        case 'testAllServers':
          _testing = true;
          final testResult = await _request('POST', '/api/speedtests', body: <String, Object?>{'action': 'realping'});
          if (testResult['ok'] == true) {
            unawaited(_watchSpeedtest());
          } else {
            _testing = false;
          }
          return testResult;
        case 'smartConnect':
          _manualDisconnect = false;
          if (_testing) return <String, Object?>{'ok': true, 'state': 'testing_already_running'};
          _testing = true;
          unawaited(_smartConnect().then((result) {
            if (result['ok'] != true) {
              _addLog('Smart connect finished without a reachable server: ${result['reason'] ?? 'unknown'}');
            }
            _testing = false;
          }).catchError((Object error) {
            _addLog('Smart connect failed: $error');
            _testing = false;
          }));
          return <String, Object?>{'ok': true, 'state': 'smart_test_started'};
        case 'importConfig':
          final raw = arguments['content']?.toString().trim() ?? '';
          final uri = Uri.tryParse(raw);
          if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https') && uri.host.isNotEmpty) {
            return await invoke('addSubscription', <String, Object?>{'url': raw});
          }
          final imported = await _request('POST', '/api/profiles/import', body: <String, Object?>{
            'content': raw,
            'isSubscription': false,
          });
          final importData = imported['data'] as Map? ?? const {};
          final importedCount = (importData['imported'] as num?)?.toInt() ?? 0;
          if (imported['ok'] == true && importedCount > 0) {
            _manualDisconnect = false;
            _testing = true;
            try {
              await _smartConnect();
            } finally {
              _testing = false;
            }
          }
          return imported;
        case 'openNativeApp':
          final runtime = _runtimeDirectory;
          final exe = runtime == null ? null : File(runtime.uri.resolve('v2rayN.exe').toFilePath());
          if (exe == null || !await exe.exists()) {
            return <String, Object?>{'ok': false, 'reason': 'native_advanced_ui_not_packaged'};
          }
          _manualDisconnect = true;
          await shutdown();
          final nativeUi = await Process.start(exe.path, const <String>[], workingDirectory: exe.parent.path);
          await nativeUi.exitCode;
          return <String, Object?>{'ok': true};
        default:
          return <String, Object?>{'ok': false, 'reason': 'unsupported_method'};
      }
    } catch (error) {
      return <String, Object?>{'ok': false, 'reason': 'native_runtime_error', 'message': error.toString()};
    }
  }

  Future<void> _checkActiveProfile(String profileId) async {
    if (_testing || _manualDisconnect || _recovering) return;
    try {
      final started = await _request(
        'POST',
        '/api/speedtests',
        body: <String, Object?>{'action': 'realping', 'profileIds': <String>[profileId]},
      );
      if (started['ok'] != true) return;
      _testing = true;
      for (var attempt = 0; attempt < 15; attempt++) {
        await Future<void>.delayed(const Duration(seconds: 1));
        if (_manualDisconnect || _recovering) return;
        final response = await _request('GET', '/api/profiles?subscriptionId=');
        final profiles = (response['data'] as List? ?? const []).whereType<Map>();
        Map? current;
        for (final profile in profiles) {
          if (profile['indexId']?.toString() == profileId) {
            current = profile;
            break;
          }
        }
        if (current == null) return;
        final delay = (current['delay'] as num?)?.toInt() ?? 0;
        if (delay != 0) {
          if (delay < 0) await _recoverUnexpectedStop();
          return;
        }
      }
      await _recoverUnexpectedStop();
    } catch (error) {
      _addLog('Active profile health check failed: $error');
    } finally {
      if (!_recovering) _testing = false;
    }
  }

  Future<void> _recoverUnexpectedStop() async {
    if (_recovering || _manualDisconnect) return;
    final now = DateTime.now();
    if (_lastRecovery != null && now.difference(_lastRecovery!) < const Duration(seconds: 30)) return;
    _lastRecovery = now;
    _recovering = true;
    _testing = true;
    try {
      _addLog('Active tunnel health failed; searching for the best reachable profile.');
      await _smartConnect();
    } catch (error) {
      _addLog('Automatic failover failed: $error');
    } finally {
      _testing = false;
      _recovering = false;
    }
  }

  Future<void> _watchSpeedtest() async {
    final deadline = DateTime.now().add(const Duration(seconds: 60));
    var lastSignature = '';
    var stableReads = 0;
    try {
      while (DateTime.now().isBefore(deadline)) {
        await Future<void>.delayed(const Duration(seconds: 1));
        final response = await _request('GET', '/api/profiles?subscriptionId=');
        final profiles = (response['data'] as List? ?? const []).whereType<Map>().toList();
        final signature = profiles.map((profile) =>
            (profile['indexId']?.toString() ?? '') + ':' + (profile['delay']?.toString() ?? '0')).join('|');
        if (signature == lastSignature) {
          stableReads++;
        } else {
          stableReads = 0;
          lastSignature = signature;
        }
        final testable = profiles.where((profile) => profile['canTest'] == true);
        if (testable.isNotEmpty
            && testable.every((profile) => (profile['delay'] as num? ?? 0) != 0)
            && stableReads >= 2) {
          break;
        }
      }
    } catch (_) {
      // The status stream will report the native process state independently.
    } finally {
      _testing = false;
    }
  }

  Future<Map<String, Object?>> _smartConnect() async {
    if (_manualDisconnect) return <String, Object?>{'ok': false, 'reason': 'user_disconnected'};
    final started = await _request('POST', '/api/speedtests',
        body: <String, Object?>{'action': 'realping'});
    if (started['ok'] != true) return started;
    if (_manualDisconnect) return <String, Object?>{'ok': false, 'reason': 'user_disconnected'};

    List<Map> profiles = <Map>[];
    var lastSignature = '';
    var stableReads = 0;
    for (var attempt = 0; attempt < 60; attempt++) {
      if (_manualDisconnect) return <String, Object?>{'ok': false, 'reason': 'user_disconnected'};
      await Future<void>.delayed(const Duration(seconds: 1));
      if (_manualDisconnect) return <String, Object?>{'ok': false, 'reason': 'user_disconnected'};
      final response = await _request('GET', '/api/profiles?subscriptionId=');
      profiles = (response['data'] as List? ?? const []).whereType<Map>().toList();
      final signature = profiles.map((profile) =>
          (profile['indexId']?.toString() ?? '') + ':' + (profile['delay']?.toString() ?? '0')).join('|');
      if (signature == lastSignature) {
        stableReads++;
      } else {
        stableReads = 0;
        lastSignature = signature;
      }
      final testable = profiles.where((profile) => profile['canTest'] == true).toList();
      if (testable.isNotEmpty && testable.every((profile) => (profile['delay'] as num? ?? 0) != 0) && stableReads >= 2) {
        break;
      }
    }

    final working = profiles.where((profile) => (profile['delay'] as num? ?? 0) > 0).toList()
      ..sort((a, b) => (a['delay'] as num).compareTo(b['delay'] as num));
    if (working.isEmpty) {
      return <String, Object?>{'ok': false, 'reason': 'no_reachable_profile'};
    }
    if (_manualDisconnect) return <String, Object?>{'ok': false, 'reason': 'user_disconnected'};
    final bestId = working.first['indexId']?.toString() ?? '';
    final selected = await _request('POST', '/api/profiles/' + Uri.encodeComponent(bestId) + '/select');
    if (selected['ok'] != true) return selected;
    if (_manualDisconnect) return <String, Object?>{'ok': false, 'reason': 'user_disconnected'};
    final connected = await _request('POST', '/api/core/start');
    return <String, Object?>{
      'ok': connected['ok'] == true,
      'selectedGuid': bestId,
      'selectedName': working.first['remarks'],
      'delay': working.first['delay'],
      'data': connected['data'],
      'reason': connected['reason'],
    };
  }

  Future<void> _syncRuntimeFiles(Directory source, Directory target) async {
    if (!await source.exists()) {
      throw StateError('The packaged upstream native runtime folder is missing: ' + source.path);
    }
    await target.create(recursive: true);
    const preservedDataDirectories = <String>{
      'bin', 'guiConfigs', 'guiDB', 'guiLogs', 'guiBackups',
      'guiFonts', 'guiTemps', 'binConfigs',
    };
    await for (final entity in source.list(followLinks: false)) {
      final name = entity.uri.pathSegments.where((part) => part.isNotEmpty).last;
      if (entity is Directory) {
        final destination = Directory(target.path + Platform.pathSeparator + name);
        if (preservedDataDirectories.contains(name) && await destination.exists()) continue;
        await _syncRuntimeFiles(entity, destination);
      } else if (entity is File) {
        await entity.copy(target.path + Platform.pathSeparator + name);
      }
    }
  }

  Future<void> _ensureStarted() async {
    if (_process != null && _baseUrl != null && _sessionToken != null) return;
    if (_starting != null) {
      await _starting;
      return;
    }
    _starting = _start();
    try {
      await _starting;
    } finally {
      _starting = null;
    }
  }

  Future<void> _start() async {
    if (!Platform.isWindows) throw UnsupportedError('Windows native bridge called on a non-Windows platform.');
    final appDirectory = Directory(File(Platform.resolvedExecutable).parent.path);
    final packagedNativeDirectory = Directory(appDirectory.uri.resolve('native/').toFilePath());
    final localRoot = Platform.environment['LOCALAPPDATA'] ?? Directory.systemTemp.path;
    final runtimeDirectory = Directory(localRoot + Platform.pathSeparator + 'LinoVPN' + Platform.pathSeparator + 'Runtime');
    await _syncRuntimeFiles(packagedNativeDirectory, runtimeDirectory);
    _runtimeDirectory = runtimeDirectory;
    final executable = File(runtimeDirectory.uri.resolve('v2rayN.WebAPI.exe').toFilePath());
    final supervisor = File(runtimeDirectory.uri.resolve('LinoRuntimeSupervisor.exe').toFilePath());
    if (!await executable.exists() || !await supervisor.exists()) {
      throw StateError('The bundled upstream runtime or its supervisor is missing.');
    }

    final probe = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = probe.port;
    await probe.close();
    final keyBytes = List<int>.generate(32, (_) => Random.secure().nextInt(256));
    final key = base64UrlEncode(keyBytes).replaceAll('=', '');

    _baseUrl = 'http://127.0.0.1:' + port.toString();
    final process = await Process.start(
      supervisor.path,
      <String>[pid.toString(), executable.path, '--urls', _baseUrl!],
      workingDirectory: runtimeDirectory.path,
      environment: <String, String>{
        'V2RAYN_WEB_API_KEY': key,
        'V2RAYN_WEB_AUTOSTART': 'false',
      },
      includeParentEnvironment: true,
      runInShell: false,
    );
    _process = process;
    process.stdout.transform(utf8.decoder).transform(const LineSplitter()).listen(_addLog);
    process.stderr.transform(utf8.decoder).transform(const LineSplitter()).listen(_addLog);
    process.exitCode.then((_) {
      if (identical(_process, process)) {
        _process = null;
        _sessionToken = null;
        _resetRuntimeState();
      }
    });

    final deadline = DateTime.now().add(const Duration(seconds: 60));
    var healthy = false;
    while (DateTime.now().isBefore(deadline)) {
      try {
        final response = await _sendRaw('GET', '/api/health');
        if (response.statusCode >= 200 && response.statusCode < 300) {
          healthy = true;
          break;
        }
      } catch (_) {
        // The server is still starting.
      }
      await Future<void>.delayed(const Duration(milliseconds: 350));
    }
    if (!healthy) {
      process.kill();
      _process = null;
      throw TimeoutException('v2rayN.WebAPI did not become healthy within 60 seconds.');
    }

    final login = await _sendRaw('POST', '/api/auth/login', body: <String, Object?>{'key': key});
    final loginText = await utf8.decoder.bind(login).join();
    final loginJson = jsonDecode(loginText) as Map<String, dynamic>;
    final loginData = loginJson['data'] as Map<String, dynamic>?;
    _sessionToken = loginData?['token']?.toString();
    if (login.statusCode < 200 || login.statusCode >= 300 || _sessionToken == null || _sessionToken!.isEmpty) {
      process.kill();
      _process = null;
      throw StateError('v2rayN.WebAPI local authentication failed.');
    }
    final runtimeStatus = await _request('GET', '/api/status');
    final statusData = runtimeStatus['data'] as Map? ?? const {};
    if (runtimeStatus['ok'] != true) {
      throw StateError('The upstream runtime did not return an authenticated status response.');
    }
    if (statusData['xrayAvailable'] != true) {
      final update = await _request('POST', '/api/core/xray/update?useProxy=false');
      if (update['ok'] != true) {
        await shutdown();
        throw StateError('The Xray core is missing and its first-run installation could not be started.');
      }
      final updateDeadline = DateTime.now().add(const Duration(minutes: 2));
      var xrayReady = false;
      while (DateTime.now().isBefore(updateDeadline)) {
        await Future<void>.delayed(const Duration(seconds: 1));
        final check = await _request('GET', '/api/status');
        final data = check['data'] as Map? ?? const {};
        if (check['ok'] == true && data['xrayAvailable'] == true) {
          xrayReady = true;
          break;
        }
      }
      if (!xrayReady) {
        await shutdown();
        throw TimeoutException('The Xray core did not become available after its first-run installation.');
      }
    }
    unawaited(_autoConnectAfterStartup());
  }

  Future<void> _autoConnectAfterStartup() async {
    if (_autoConnectStarted) return;
    _autoConnectStarted = true;
    try {
      final status = await _request('GET', '/api/status');
      final statusData = status['data'] as Map? ?? const {};
      if (status['ok'] != true) return;
      if (statusData['coreRunning'] == true) {
        _manualDisconnect = false;
        return;
      }
      if (_manualDisconnect) return;
      final profiles = await _request('GET', '/api/profiles?subscriptionId=');
      final items = profiles['data'] as List? ?? const [];
      if (profiles['ok'] != true || items.isEmpty) return;
      _testing = true;
      await _smartConnect();
    } catch (error) {
      _addLog('Auto-connect skipped: $error');
    } finally {
      _testing = false;
    }
  }

  Future<HttpClientResponse> _sendRaw(
    String method,
    String path, {
    Map<String, Object?>? body,
    bool authenticated = false,
  }) async {
    final request = await _http.openUrl(method, Uri.parse((_baseUrl ?? '') + path));
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    if (authenticated && _sessionToken != null) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer ' + _sessionToken!);
    }
    if (body != null) {
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(body));
    }
    return request.close();
  }

  Future<Map<String, Object?>> _request(
    String method,
    String path, {
    Map<String, Object?>? body,
  }) async {
    final response = await _sendRaw(method, path, body: body, authenticated: true);
    final responseText = await utf8.decoder.bind(response).join();
    final decoded = responseText.isEmpty ? <String, dynamic>{} : jsonDecode(responseText);
    if (decoded is Map<String, dynamic>) {
      final success = decoded['success'] == true && response.statusCode >= 200 && response.statusCode < 300;
      return <String, Object?>{
        'ok': success,
        'data': decoded['data'],
        'code': decoded['code'],
        'reason': success ? null : (decoded['code'] ?? 'http_' + response.statusCode.toString()),
        'message': decoded['message'] ?? decoded['messageKey'],
      };
    }
    return <String, Object?>{
      'ok': response.statusCode >= 200 && response.statusCode < 300,
      'data': decoded,
      'reason': response.statusCode >= 200 && response.statusCode < 300 ? null : 'http_' + response.statusCode.toString(),
    };
  }

  void _resetRuntimeState() {
    _autoConnectStarted = false;
    _recovering = false;
    _lastCoreRunning = false;
    _lastHealthCheck = null;
    _lastRecovery = null;
    _suppressFailoverUntil = null;
    _lastProfileId = '';
    _lastProfileName = '';
    _lastRuntimeState = 'stopped';
    _lastTraffic = null;
    _testing = false;
  }

  void _addLog(String line) {
    _recentLogs.add(line);
    if (_recentLogs.length > 100) _recentLogs.removeAt(0);
  }

  Future<void> shutdown() async {
    final process = _process;
    if (process == null) {
      _resetRuntimeState();
      return;
    }
    try {
      await _request('POST', '/api/core/stop');
      await _request('POST', '/api/auth/logout');
      process.stdin.writeln('stop');
      await process.stdin.flush();
      await process.exitCode.timeout(const Duration(seconds: 10));
    } catch (_) {
      try {
        await Process.run('taskkill', <String>['/PID', process.pid.toString(), '/T', '/F']);
      } catch (_) {
        process.kill();
      }
    }
    _process = null;
    _sessionToken = null;
    _resetRuntimeState();
  }
}
