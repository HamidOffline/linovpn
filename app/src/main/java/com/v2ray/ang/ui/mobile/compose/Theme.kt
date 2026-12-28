package com.v2ray.ang.ui.mobile.compose

import android.app.Activity
import android.os.Build
import androidx.appcompat.app.AppCompatDelegate
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Typography
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.dynamicDarkColorScheme
import androidx.compose.material3.dynamicLightColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.SideEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.compositionLocalOf
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.core.view.WindowCompat
import com.v2ray.ang.AppConfig
import com.v2ray.ang.R
import com.v2ray.ang.handler.AppNotificationManager
import com.v2ray.ang.handler.MmkvManager
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

val VazirmatnFontFamily = FontFamily(
    Font(R.font.vazirmatn_regular, FontWeight.Light),
    Font(R.font.vazirmatn_regular, FontWeight.Normal),
    Font(R.font.vazirmatn_medium, FontWeight.Medium),
    Font(R.font.vazirmatn_semibold, FontWeight.SemiBold),
    Font(R.font.vazirmatn_bold, FontWeight.Bold),
)

private val BaseTypography = Typography()

val LinoVazirTypography = Typography(
    displayLarge = BaseTypography.displayLarge.copy(fontFamily = VazirmatnFontFamily),
    displayMedium = BaseTypography.displayMedium.copy(fontFamily = VazirmatnFontFamily),
    displaySmall = BaseTypography.displaySmall.copy(fontFamily = VazirmatnFontFamily),
    headlineLarge = BaseTypography.headlineLarge.copy(fontFamily = VazirmatnFontFamily),
    headlineMedium = BaseTypography.headlineMedium.copy(fontFamily = VazirmatnFontFamily),
    headlineSmall = BaseTypography.headlineSmall.copy(fontFamily = VazirmatnFontFamily),
    titleLarge = BaseTypography.titleLarge.copy(fontFamily = VazirmatnFontFamily),
    titleMedium = BaseTypography.titleMedium.copy(fontFamily = VazirmatnFontFamily),
    titleSmall = BaseTypography.titleSmall.copy(fontFamily = VazirmatnFontFamily),
    bodyLarge = BaseTypography.bodyLarge.copy(fontFamily = VazirmatnFontFamily),
    bodyMedium = BaseTypography.bodyMedium.copy(fontFamily = VazirmatnFontFamily),
    bodySmall = BaseTypography.bodySmall.copy(fontFamily = VazirmatnFontFamily),
    labelLarge = BaseTypography.labelLarge.copy(fontFamily = VazirmatnFontFamily),
    labelMedium = BaseTypography.labelMedium.copy(fontFamily = VazirmatnFontFamily),
    labelSmall = BaseTypography.labelSmall.copy(fontFamily = VazirmatnFontFamily),
)

// ==================== LinoVPN Luxury Royal Gold Palette (Default) ====================
private val GoldLightColor = lightColorScheme(
    primary = Color(0xFF9A6F00), // Crown Royal Gold (WCAG AA on light cream)
    onPrimary = Color(0xFFFFFFFF),
    primaryContainer = Color(0xFFFFE082), // Soft Champagne Gold Leaf
    onPrimaryContainer = Color(0xFF2B1D00),
    secondary = Color(0xFFB8860B), // Rich Goldenrod
    onSecondary = Color(0xFFFFFFFF),
    secondaryContainer = Color(0xFFFFECB3),
    onSecondaryContainer = Color(0xFF332200),
    tertiary = Color(0xFF008F63), // Emerald Ping Contrast
    onTertiary = Color(0xFFFFFFFF),
    tertiaryContainer = Color(0xFFC5F7E5),
    onTertiaryContainer = Color(0xFF00291D),
    error = Color(0xFFC62828),
    errorContainer = Color(0xFFFFDAD6),
    onError = Color(0xFFFFFFFF),
    onErrorContainer = Color(0xFF410002),
    background = Color(0xFFFFFDF7), // Warm Ivory Silk
    onBackground = Color(0xFF1F1A10),
    surface = Color(0xFFFFFEFA),
    onSurface = Color(0xFF1F1A10),
    surfaceVariant = Color(0xFFF3EAD5),
    onSurfaceVariant = Color(0xFF574C35),
    outline = Color(0xFF96845E),
    outlineVariant = Color(0xFFE3D6B8),
    inverseSurface = Color(0xFF2B2417),
    inverseOnSurface = Color(0xFFFFF8EA),
    inversePrimary = Color(0xFFF5C542),
    scrim = Color(0xFF000000),
    surfaceTint = Color(0xFF9A6F00),
    surfaceContainerLowest = Color(0xFFFFFFFF),
    surfaceContainerLow = Color(0xFFFFFBF0),
    surfaceContainer = Color(0xFFFAF2DF),
    surfaceContainerHigh = Color(0xFFF4E9CE),
    surfaceContainerHighest = Color(0xFFEDE0BE),
)

private val GoldDarkColor = darkColorScheme(
    primary = Color(0xFFF5C542), // Luminous 24K Royal Gold
    onPrimary = Color(0xFF261A00),
    primaryContainer = Color(0xFF5C4300), // Burnished Imperial Gold
    onPrimaryContainer = Color(0xFFFFE599),
    secondary = Color(0xFFE0A82E), // Warm Amber Gold
    onSecondary = Color(0xFF261900),
    secondaryContainer = Color(0xFF42310A),
    onSecondaryContainer = Color(0xFFFFE09E),
    tertiary = Color(0xFF2EE59D), // Neon Emerald Ping
    onTertiary = Color(0xFF003321),
    tertiaryContainer = Color(0xFF005238),
    onTertiaryContainer = Color(0xFFA8F7DB),
    error = Color(0xFFFF6B7A),
    errorContainer = Color(0xFF8C1D2E),
    onError = Color(0xFF47000D),
    onErrorContainer = Color(0xFFFFDAD6),
    background = Color(0xFF0E0C08), // Deep Obsidian Velvet
    onBackground = Color(0xFFF7F0E1),
    surface = Color(0xFF0E0C08),
    onSurface = Color(0xFFF7F0E1),
    surfaceVariant = Color(0xFF262015),
    onSurfaceVariant = Color(0xFFCFC2A5),
    outline = Color(0xFF7D6E4D),
    outlineVariant = Color(0xFF3A311F),
    inverseSurface = Color(0xFFF7F0E1),
    inverseOnSurface = Color(0xFF1C170E),
    inversePrimary = Color(0xFF9A6F00),
    scrim = Color(0xFF000000),
    surfaceTint = Color(0xFFF5C542),
    surfaceContainerLowest = Color(0xFF080705),
    surfaceContainerLow = Color(0xFF14110B),
    surfaceContainer = Color(0xFF1B170F),
    surfaceContainerHigh = Color(0xFF241E14),
    surfaceContainerHighest = Color(0xFF2F281A),
)

// ==================== LinoVPN Classic Ocean Blue Palette ====================
private val BlueLightColor = lightColorScheme(
    primary = Color(0xFF006AE6),
    onPrimary = Color(0xFFFFFFFF),
    primaryContainer = Color(0xFFD6EAFF),
    onPrimaryContainer = Color(0xFF002359),
    secondary = Color(0xFF00B4E6),
    onSecondary = Color(0xFFFFFFFF),
    secondaryContainer = Color(0xFFCFF5FF),
    onSecondaryContainer = Color(0xFF003547),
    tertiary = Color(0xFF00A878),
    onTertiary = Color(0xFFFFFFFF),
    tertiaryContainer = Color(0xFFC5F7E5),
    onTertiaryContainer = Color(0xFF00291D),
    error = Color(0xFFD32F2F),
    errorContainer = Color(0xFFFFDAD6),
    onError = Color(0xFFFFFFFF),
    onErrorContainer = Color(0xFF410002),
    background = Color(0xFFF4F8FF),
    onBackground = Color(0xFF0C1829),
    surface = Color(0xFFF8FBFF),
    onSurface = Color(0xFF0C1829),
    surfaceVariant = Color(0xFFE3EEF9),
    onSurfaceVariant = Color(0xFF44566C),
    outline = Color(0xFF7B93B0),
    outlineVariant = Color(0xFFCDDDF0),
    inverseSurface = Color(0xFF152236),
    inverseOnSurface = Color(0xFFEBF3FF),
    inversePrimary = Color(0xFF38C6FF),
    scrim = Color(0xFF000000),
    surfaceTint = Color(0xFF006AE6),
    surfaceContainerLowest = Color(0xFFFFFFFF),
    surfaceContainerLow = Color(0xFFFFFFFF),
    surfaceContainer = Color(0xFFEEF5FF),
    surfaceContainerHigh = Color(0xFFE5F0FF),
    surfaceContainerHighest = Color(0xFFD9E8FC),
)

private val BlueDarkColor = darkColorScheme(
    primary = Color(0xFF2CC5FF),
    onPrimary = Color(0xFF002642),
    primaryContainer = Color(0xFF004599),
    onPrimaryContainer = Color(0xFFD6EEFF),
    secondary = Color(0xFF1A8CFF),
    onSecondary = Color(0xFFFFFFFF),
    secondaryContainer = Color(0xFF0D3366),
    onSecondaryContainer = Color(0xFFCCE5FF),
    tertiary = Color(0xFF00E0A4),
    onTertiary = Color(0xFF003324),
    tertiaryContainer = Color(0xFF00523B),
    onTertiaryContainer = Color(0xFFA8F7DF),
    error = Color(0xFFFF6B7A),
    errorContainer = Color(0xFF8C1D2E),
    onError = Color(0xFF47000D),
    onErrorContainer = Color(0xFFFFDAD6),
    background = Color(0xFF0B1526),
    onBackground = Color(0xFFEBF3FF),
    surface = Color(0xFF0B1526),
    onSurface = Color(0xFFEBF3FF),
    surfaceVariant = Color(0xFF172742),
    onSurfaceVariant = Color(0xFF9EB4D1),
    outline = Color(0xFF4A6282),
    outlineVariant = Color(0xFF223654),
    inverseSurface = Color(0xFFEBF3FF),
    inverseOnSurface = Color(0xFF0C1829),
    inversePrimary = Color(0xFF006AE6),
    scrim = Color(0xFF000000),
    surfaceTint = Color(0xFF2CC5FF),
    surfaceContainerLowest = Color(0xFF060C17),
    surfaceContainerLow = Color(0xFF0F1C31),
    surfaceContainer = Color(0xFF13223B),
    surfaceContainerHigh = Color(0xFF182A47),
    surfaceContainerHighest = Color(0xFF203659),
)

// ==================== Dynamic Multi-Color Palette Builder ====================
private fun buildLinoLightScheme(
    primary: Color,
    primaryContainer: Color,
    onPrimaryContainer: Color,
    secondary: Color,
    secondaryContainer: Color,
    bgTint: Color,
    surfaceTintLow: Color,
    surfaceTintMid: Color,
    surfaceTintHigh: Color,
    outlineColor: Color,
    outlineVar: Color
) = lightColorScheme(
    primary = primary,
    onPrimary = Color(0xFFFFFFFF),
    primaryContainer = primaryContainer,
    onPrimaryContainer = onPrimaryContainer,
    secondary = secondary,
    onSecondary = Color(0xFFFFFFFF),
    secondaryContainer = secondaryContainer,
    onSecondaryContainer = onPrimaryContainer,
    tertiary = Color(0xFF008F63),
    onTertiary = Color(0xFFFFFFFF),
    tertiaryContainer = Color(0xFFC5F7E5),
    onTertiaryContainer = Color(0xFF00291D),
    error = Color(0xFFC62828),
    errorContainer = Color(0xFFFFDAD6),
    onError = Color(0xFFFFFFFF),
    onErrorContainer = Color(0xFF410002),
    background = bgTint,
    onBackground = Color(0xFF14171A),
    surface = bgTint,
    onSurface = Color(0xFF14171A),
    surfaceVariant = surfaceTintMid,
    onSurfaceVariant = Color(0xFF4A5058),
    outline = outlineColor,
    outlineVariant = outlineVar,
    inverseSurface = Color(0xFF1E2228),
    inverseOnSurface = Color(0xFFF5F7FA),
    inversePrimary = primaryContainer,
    scrim = Color(0xFF000000),
    surfaceTint = primary,
    surfaceContainerLowest = Color(0xFFFFFFFF),
    surfaceContainerLow = surfaceTintLow,
    surfaceContainer = surfaceTintMid,
    surfaceContainerHigh = surfaceTintHigh,
    surfaceContainerHighest = outlineVar,
)

private fun buildLinoDarkScheme(
    primary: Color,
    onPrimary: Color,
    primaryContainer: Color,
    onPrimaryContainer: Color,
    secondary: Color,
    secondaryContainer: Color,
    bgDark: Color,
    surfLow: Color,
    surfMid: Color,
    surfHigh: Color,
    surfHighest: Color,
    outlineColor: Color,
    outlineVar: Color
) = darkColorScheme(
    primary = primary,
    onPrimary = onPrimary,
    primaryContainer = primaryContainer,
    onPrimaryContainer = onPrimaryContainer,
    secondary = secondary,
    onSecondary = onPrimary,
    secondaryContainer = secondaryContainer,
    onSecondaryContainer = onPrimaryContainer,
    tertiary = Color(0xFF2EE59D),
    onTertiary = Color(0xFF003321),
    tertiaryContainer = Color(0xFF005238),
    onTertiaryContainer = Color(0xFFA8F7DB),
    error = Color(0xFFFF6B7A),
    errorContainer = Color(0xFF8C1D2E),
    onError = Color(0xFF47000D),
    onErrorContainer = Color(0xFFFFDAD6),
    background = bgDark,
    onBackground = Color(0xFFF2F5F8),
    surface = bgDark,
    onSurface = Color(0xFFF2F5F8),
    surfaceVariant = surfHigh,
    onSurfaceVariant = Color(0xFFB8C2CE),
    outline = outlineColor,
    outlineVariant = outlineVar,
    inverseSurface = Color(0xFFF2F5F8),
    inverseOnSurface = bgDark,
    inversePrimary = primaryContainer,
    scrim = Color(0xFF000000),
    surfaceTint = primary,
    surfaceContainerLowest = Color(0xFF07080A),
    surfaceContainerLow = surfLow,
    surfaceContainer = surfMid,
    surfaceContainerHigh = surfHigh,
    surfaceContainerHighest = surfHighest,
)

private val EmeraldLightColor = buildLinoLightScheme(
    primary = Color(0xFF00875A), primaryContainer = Color(0xFFBDF5DE), onPrimaryContainer = Color(0xFF002819),
    secondary = Color(0xFF00A878), secondaryContainer = Color(0xFFD6F9EC),
    bgTint = Color(0xFFF4FCF8), surfaceTintLow = Color(0xFFFAFFFC), surfaceTintMid = Color(0xFFE7F7F0),
    surfaceTintHigh = Color(0xFFD9F0E6), outlineColor = Color(0xFF6B9986), outlineVar = Color(0xFFC4E3D5)
)
private val EmeraldDarkColor = buildLinoDarkScheme(
    primary = Color(0xFF2EE59D), onPrimary = Color(0xFF00291A), primaryContainer = Color(0xFF005236),
    onPrimaryContainer = Color(0xFFB8FCE0), secondary = Color(0xFF19C37D), secondaryContainer = Color(0xFF0A3D2A),
    bgDark = Color(0xFF081410), surfLow = Color(0xFF0D1D17), surfMid = Color(0xFF12261F),
    surfHigh = Color(0xFF183228), surfHighest = Color(0xFF204034), outlineColor = Color(0xFF477865), outlineVar = Color(0xFF213D32)
)

private val PurpleLightColor = buildLinoLightScheme(
    primary = Color(0xFF7B2CBF), primaryContainer = Color(0xFFECD8FF), onPrimaryContainer = Color(0xFF29004D),
    secondary = Color(0xFF9D4EDD), secondaryContainer = Color(0xFFF3E6FF),
    bgTint = Color(0xFFFAF6FF), surfaceTintLow = Color(0xFFFDFBFF), surfaceTintMid = Color(0xFFF1E8FA),
    surfaceTintHigh = Color(0xFFE8DAF5), outlineColor = Color(0xFF8C73A6), outlineVar = Color(0xFFD8C6EB)
)
private val PurpleDarkColor = buildLinoDarkScheme(
    primary = Color(0xFFC77DFF), onPrimary = Color(0xFF2B004D), primaryContainer = Color(0xFF521882),
    onPrimaryContainer = Color(0xFFF0DBFF), secondary = Color(0xFFA855F7), secondaryContainer = Color(0xFF3A125C),
    bgDark = Color(0xFF100A17), surfLow = Color(0xFF181022), surfMid = Color(0xFF20152E),
    surfHigh = Color(0xFF291C3B), surfHighest = Color(0xFF34244A), outlineColor = Color(0xFF6D528C), outlineVar = Color(0xFF36244A)
)

private val CrimsonLightColor = buildLinoLightScheme(
    primary = Color(0xFFC81E3A), primaryContainer = Color(0xFFFFD6DC), onPrimaryContainer = Color(0xFF40000D),
    secondary = Color(0xFFE53955), secondaryContainer = Color(0xFFFFE5E9),
    bgTint = Color(0xFFFFF6F7), surfaceTintLow = Color(0xFFFFFBFC), surfaceTintMid = Color(0xFFFCE8EB),
    surfaceTintHigh = Color(0xFFF7DADF), outlineColor = Color(0xFFA66F79), outlineVar = Color(0xFFEBC6CD)
)
private val CrimsonDarkColor = buildLinoDarkScheme(
    primary = Color(0xFFFF5C77), onPrimary = Color(0xFF40000E), primaryContainer = Color(0xFF7D1126),
    onPrimaryContainer = Color(0xFFFFD6DD), secondary = Color(0xFFFB7185), secondaryContainer = Color(0xFF570E1D),
    bgDark = Color(0xFF16090C), surfLow = Color(0xFF200E12), surfMid = Color(0xFF2B1318),
    surfHigh = Color(0xFF361920), surfHighest = Color(0xFF442029), outlineColor = Color(0xFF8C4F5C), outlineVar = Color(0xFF452028)
)

private val OrangeLightColor = buildLinoLightScheme(
    primary = Color(0xFFD95B00), primaryContainer = Color(0xFFFFDEC2), onPrimaryContainer = Color(0xFF3D1700),
    secondary = Color(0xFFF97316), secondaryContainer = Color(0xFFFFECDB),
    bgTint = Color(0xFFFFF8F2), surfaceTintLow = Color(0xFFFFFCF9), surfaceTintMid = Color(0xFFFAEDE2),
    surfaceTintHigh = Color(0xFFF5E1D0), outlineColor = Color(0xFFA67B5B), outlineVar = Color(0xFFE8CFB8)
)
private val OrangeDarkColor = buildLinoDarkScheme(
    primary = Color(0xFFFF9248), onPrimary = Color(0xFF3B1600), primaryContainer = Color(0xFF7D3400),
    onPrimaryContainer = Color(0xFFFFE0C7), secondary = Color(0xFFFB923C), secondaryContainer = Color(0xFF572400),
    bgDark = Color(0xFF150D07), surfLow = Color(0xFF1F130B), surfMid = Color(0xFF291A0F),
    surfHigh = Color(0xFF362214), surfHighest = Color(0xFF452C1B), outlineColor = Color(0xFF8A5E3E), outlineVar = Color(0xFF422A19)
)

private val RoseLightColor = buildLinoLightScheme(
    primary = Color(0xFFCC2973), primaryContainer = Color(0xFFFFD6E9), onPrimaryContainer = Color(0xFF40001F),
    secondary = Color(0xFFEC4899), secondaryContainer = Color(0xFFFFE6F2),
    bgTint = Color(0xFFFFF6FA), surfaceTintLow = Color(0xFFFFFBFD), surfaceTintMid = Color(0xFFFCE8F1),
    surfaceTintHigh = Color(0xFFF7DAE8), outlineColor = Color(0xFFA36D88), outlineVar = Color(0xFFEBC5D8)
)
private val RoseDarkColor = buildLinoDarkScheme(
    primary = Color(0xFFFF6EB4), onPrimary = Color(0xFF400020), primaryContainer = Color(0xFF7A1546),
    onPrimaryContainer = Color(0xFFFFD6EA), secondary = Color(0xFFF472B6), secondaryContainer = Color(0xFF541031),
    bgDark = Color(0xFF160910), surfLow = Color(0xFF200E18), surfMid = Color(0xFF2B1320),
    surfHigh = Color(0xFF361929), surfHighest = Color(0xFF452134), outlineColor = Color(0xFF8A4E6E), outlineVar = Color(0xFF422033)
)

private val TealLightColor = buildLinoLightScheme(
    primary = Color(0xFF007E8A), primaryContainer = Color(0xFFBDF2F7), onPrimaryContainer = Color(0xFF002529),
    secondary = Color(0xFF06B6D4), secondaryContainer = Color(0xFFD6F7FA),
    bgTint = Color(0xFFF4FCFD), surfaceTintLow = Color(0xFFFAFEFF), surfaceTintMid = Color(0xFFE6F5F7),
    surfaceTintHigh = Color(0xFFD7EEF2), outlineColor = Color(0xFF669199), outlineVar = Color(0xFFC0DFE6)
)
private val TealDarkColor = buildLinoDarkScheme(
    primary = Color(0xFF26D9EB), onPrimary = Color(0xFF00262B), primaryContainer = Color(0xFF005159),
    onPrimaryContainer = Color(0xFFBDF7FC), secondary = Color(0xFF22D3EE), secondaryContainer = Color(0xFF083940),
    bgDark = Color(0xFF071316), surfLow = Color(0xFF0C1C20), surfMid = Color(0xFF11252B),
    surfHigh = Color(0xFF173138), surfHighest = Color(0xFF1F404A), outlineColor = Color(0xFF45737D), outlineVar = Color(0xFF1F3B42)
)

// Semantic Colors
val colorPing = Color(0xFF00B87C) // Fresh Emerald Green
val colorPingRed = Color(0xFFE53955) // Crisp Coral Red
val colorConfigType = Color(0xFFD4A017) // Royal Gold Accent fallback
val colorFabActive = Color(0xFFD4A017) // Royal Gold FAB fallback
val colorFabInactiveLight = Color(0xFF7D7259)
val colorFabInactiveDark = Color(0xFF362E1F)
val dividerColorLight = Color(0xFFE3D6B8)
val dividerColorDark = Color(0xFF332B1B)

data class LinoThemeOption(
    val id: String,
    val swatchColor: Color
)

object ThemeManager {
    const val THEME_GOLD = "gold"
    const val THEME_BLUE = "blue"
    const val THEME_EMERALD = "emerald"
    const val THEME_PURPLE = "purple"
    const val THEME_CRIMSON = "crimson"
    const val THEME_ORANGE = "orange"
    const val THEME_ROSE = "rose"
    const val THEME_TEAL = "teal"

    val allThemes: List<LinoThemeOption> = listOf(
        LinoThemeOption(THEME_GOLD, Color(0xFFF5C542)),
        LinoThemeOption(THEME_BLUE, Color(0xFF2CC5FF)),
        LinoThemeOption(THEME_EMERALD, Color(0xFF2EE59D)),
        LinoThemeOption(THEME_PURPLE, Color(0xFFC77DFF)),
        LinoThemeOption(THEME_CRIMSON, Color(0xFFFF5C77)),
        LinoThemeOption(THEME_ORANGE, Color(0xFFFF9248)),
        LinoThemeOption(THEME_ROSE, Color(0xFFFF6EB4)),
        LinoThemeOption(THEME_TEAL, Color(0xFF26D9EB)),
    )

    private val _themeMode = MutableStateFlow(
        MmkvManager.decodeSettingsString(AppConfig.PREF_UI_MODE_NIGHT, "0") ?: "0"
    )
    val themeMode: StateFlow<String> = _themeMode.asStateFlow()

    private val _colorTheme = MutableStateFlow(
        MmkvManager.decodeSettingsString(AppConfig.PREF_COLOR_THEME, THEME_GOLD) ?: THEME_GOLD
    )
    val colorTheme: StateFlow<String> = _colorTheme.asStateFlow()

    // Default to false so LinoVPN's Gold / Blue brand palette is active out of the box
    private val _dynamicColorEnabled = MutableStateFlow(
        MmkvManager.decodeSettingsBool(AppConfig.PREF_DYNAMIC_COLOR, false)
    )
    val dynamicColorEnabled: StateFlow<Boolean> = _dynamicColorEnabled.asStateFlow()

    fun setThemeMode(mode: String) {
        MmkvManager.encodeSettings(AppConfig.PREF_UI_MODE_NIGHT, mode)
        _themeMode.value = mode
        val nightMode = when (mode) {
            "1" -> AppCompatDelegate.MODE_NIGHT_NO
            "2" -> AppCompatDelegate.MODE_NIGHT_YES
            else -> AppCompatDelegate.MODE_NIGHT_FOLLOW_SYSTEM
        }
        AppCompatDelegate.setDefaultNightMode(nightMode)
    }

    fun toggleLightDark(currentlyDark: Boolean) {
        setThemeMode(if (currentlyDark) "1" else "2")
    }

    fun setColorTheme(theme: String) {
        MmkvManager.encodeSettings(AppConfig.PREF_COLOR_THEME, theme)
        _colorTheme.value = theme
    }

    fun setDynamicColorEnabled(enabled: Boolean) {
        MmkvManager.encodeSettings(AppConfig.PREF_DYNAMIC_COLOR, enabled)
        _dynamicColorEnabled.value = enabled
    }

    fun refresh() {
        _themeMode.value =
            MmkvManager.decodeSettingsString(AppConfig.PREF_UI_MODE_NIGHT, "0") ?: "0"
        _colorTheme.value =
            MmkvManager.decodeSettingsString(AppConfig.PREF_COLOR_THEME, THEME_GOLD) ?: THEME_GOLD
        _dynamicColorEnabled.value =
            MmkvManager.decodeSettingsBool(AppConfig.PREF_DYNAMIC_COLOR, false)
    }
}

@Composable
fun resolveDarkTheme(): Boolean {
    val mode by ThemeManager.themeMode.collectAsState()
    return when (mode) {
        "1" -> false
        "2" -> true
        else -> isSystemInDarkTheme()
    }
}

val LocalDarkTheme = compositionLocalOf { false }

@Composable
fun AppTheme(
    darkTheme: Boolean = resolveDarkTheme(),
    content: @Composable () -> Unit
) {
    val dynamicColor by ThemeManager.dynamicColorEnabled.collectAsState()
    val palette by ThemeManager.colorTheme.collectAsState()
    val context = LocalContext.current
    val colorScheme = when {
        dynamicColor && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S -> {
            if (darkTheme) dynamicDarkColorScheme(context) else dynamicLightColorScheme(context)
        }
        palette == ThemeManager.THEME_BLUE -> if (darkTheme) BlueDarkColor else BlueLightColor
        palette == ThemeManager.THEME_EMERALD -> if (darkTheme) EmeraldDarkColor else EmeraldLightColor
        palette == ThemeManager.THEME_PURPLE -> if (darkTheme) PurpleDarkColor else PurpleLightColor
        palette == ThemeManager.THEME_CRIMSON -> if (darkTheme) CrimsonDarkColor else CrimsonLightColor
        palette == ThemeManager.THEME_ORANGE -> if (darkTheme) OrangeDarkColor else OrangeLightColor
        palette == ThemeManager.THEME_ROSE -> if (darkTheme) RoseDarkColor else RoseLightColor
        palette == ThemeManager.THEME_TEAL -> if (darkTheme) TealDarkColor else TealLightColor
        else -> if (darkTheme) GoldDarkColor else GoldLightColor
    }
    val view = LocalView.current
    if (!view.isInEditMode) {
        SideEffect {
            val activity = view.context as? Activity ?: return@SideEffect
            val window = activity.window
            WindowCompat.getInsetsController(window, view).apply {
                isAppearanceLightStatusBars = !darkTheme
                isAppearanceLightNavigationBars = !darkTheme
            }
        }
    }

    CompositionLocalProvider(
        LocalDarkTheme provides darkTheme,
        LocalAppNotification provides AppNotificationManager
    ) {
        MaterialTheme(
            colorScheme = colorScheme,
            typography = LinoVazirTypography
        ) {
            Box(modifier = Modifier.fillMaxSize()) {
                AppNotificationBridge()
                content()
            }
        }
    }
}
