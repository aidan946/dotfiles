// Shows every Herdr notification as a silent system notification instead of an in-app toast.
// Clicking it runs its action in Herdr (such as going to the agent).

import { View, div } from "gpui-kit";
import { props, closeOverlay, exec, checking } from "herdr";

// Detached with no output held open, so it can wait for a click after this view has closed.
const SEND = `
exec </dev/null >/dev/null 2>&1
command=$1 args=$2; shift 2
if [ -z "$command" ]; then exec notify-send "$@"; fi
picked=$(notify-send --action=default=Open "$@")
if [ "$picked" = default ]; then exec herdr-app do "$command" "$args"; fi
`;

export default class SystemToast extends View {
  init(_props, cx) {
    if (checking()) return;
    const p = props() ?? {};
    cx.spawn(async () => {
      try {
        const options = ["--app-name=Herdr", "--icon=herdr-app", "--hint=boolean:suppress-sound:true"];
        if (p.timeout > 0) options.push(`--expire-time=${Math.round(p.timeout)}`);
        await exec("setsid", ["-f", "sh", "-c", SEND, "herdr-toast",
          p.action?.name ?? "", JSON.stringify(p.action?.args ?? {}),
          ...options, "--", p.title || "Herdr", p.body ?? ""]);
      } finally { closeOverlay(p.overlay); }
    });
  }

  render() { return div(); }
}
