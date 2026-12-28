package com.v2ray.ang.lino

import com.v2ray.ang.handler.MmkvManager

object LinoSettingsStore {
    private const val KEY_ONBOARDING_COMPLETED = "lino_onboarding_completed"
    private const val KEY_DEFAULT_DOUBLE_COLUMN_APPLIED = "lino_default_double_column_applied"
    private const val KEY_PERSIAN_DEFAULT_APPLIED_V310 = "lino_persian_default_v310"

    var onboardingCompleted: Boolean
        get() = MmkvManager.decodeSettingsBool(KEY_ONBOARDING_COMPLETED, false)
        set(value) {
            MmkvManager.encodeSettings(KEY_ONBOARDING_COMPLETED, value)
        }

    var defaultDoubleColumnApplied: Boolean
        get() = MmkvManager.decodeSettingsBool(KEY_DEFAULT_DOUBLE_COLUMN_APPLIED, false)
        set(value) {
            MmkvManager.encodeSettings(KEY_DEFAULT_DOUBLE_COLUMN_APPLIED, value)
        }

    var persianDefaultAppliedV310: Boolean
        get() = MmkvManager.decodeSettingsBool(KEY_PERSIAN_DEFAULT_APPLIED_V310, false)
        set(value) {
            MmkvManager.encodeSettings(KEY_PERSIAN_DEFAULT_APPLIED_V310, value)
        }
}
