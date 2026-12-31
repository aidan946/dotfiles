import qs.Modules.Plugins
import qs.Services

PluginComponent {
    pillIcon: "settings"
    pillClickAction: () => PopoutService.focusOrToggleSettings()
}
