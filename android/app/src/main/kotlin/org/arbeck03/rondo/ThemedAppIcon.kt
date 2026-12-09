package org.arbeck03.rondo

import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager

/**
 * Switches the launcher icon to match the colour theme.
 *
 * Android cannot recolour an icon at run time, so the manifest declares one
 * launcher alias per dark theme (icon background = the theme's background,
 * logo = its accent) next to the default alias, and exactly one is enabled.
 * The change is applied when the app leaves the screen: changing launcher
 * components while the app is in front makes some launchers close it.
 */
object ThemedAppIcon {
    private const val PREFS = "themed_app_icon"
    private const val KEY_WANTED = "wanted"
    private const val DEFAULT_ALIAS = "com.ryanheise.audioservice.AudioServiceActivity"

    /** Colour theme name → alias class (without the package). */
    private val THEMED = mapOf(
        "graphiteAmber" to "IconGraphiteAmber",
        "deepSeaCoral" to "IconDeepSeaCoral",
        "inkLilac" to "IconInkLilac",
        "blackIce" to "IconBlackIce",
        "oliveChartreuse" to "IconOliveChartreuse",
        "inkVolt" to "IconInkVolt",
    )

    /** Remembers the icon for [theme]; light and unknown themes use the default icon. */
    fun request(context: Context, theme: String?) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit().putString(KEY_WANTED, aliasFor(context, theme)).apply()
    }

    /** Enables the requested alias and disables the others. */
    fun apply(context: Context) {
        val wanted = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY_WANTED, null) ?: return
        val pm = context.packageManager
        val all = listOf(DEFAULT_ALIAS) + THEMED.values.map { "${context.packageName}.$it" }
        if (wanted !in all) return
        val target = ComponentName(context, wanted)
        // Turn the new one on before the old ones off, so a launcher entry always exists.
        setEnabled(pm, target, true)
        for (name in all) if (name != wanted) setEnabled(pm, ComponentName(context, name), false)
    }

    private fun aliasFor(context: Context, theme: String?): String =
        THEMED[theme]?.let { "${context.packageName}.$it" } ?: DEFAULT_ALIAS

    private fun isEnabled(pm: PackageManager, component: ComponentName, default: Boolean): Boolean =
        when (pm.getComponentEnabledSetting(component)) {
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED -> true
            PackageManager.COMPONENT_ENABLED_STATE_DISABLED -> false
            else -> default
        }

    private fun setEnabled(pm: PackageManager, component: ComponentName, enabled: Boolean) {
        val manifestDefault = component.className == DEFAULT_ALIAS
        if (isEnabled(pm, component, manifestDefault) == enabled) return
        pm.setComponentEnabledSetting(
            component,
            if (enabled) {
                PackageManager.COMPONENT_ENABLED_STATE_ENABLED
            } else {
                PackageManager.COMPONENT_ENABLED_STATE_DISABLED
            },
            PackageManager.DONT_KILL_APP,
        )
    }
}
