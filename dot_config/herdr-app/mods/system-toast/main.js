// Shows every Herdr notification as a silent system notification instead of an in-app toast.
// Clicking it runs its action in Herdr (such as going to the agent).

import { View, div } from "gpui-kit";
import { agents, spaces, props, closeOverlay, exec, checking } from "herdr";

// Detached with no output held open, so it can wait for a click after this view has closed.
const SEND = `
exec </dev/null >/dev/null 2>&1
command=$1 args=$2 label=$3; shift 3
if [ -z "$command" ]; then exec notify-send "$@"; fi
picked=$(notify-send --action="default=$label" --action="open=$label" "$@")
case "$picked" in
  default|open) exec herdr-app do "$command" "$args" ;;
esac
`;

function cleanLabel(value) {
  return (value ?? "").replace(/\s+/g, " ").trim();
}

function agentMessage(p, agent) {
  const title = cleanLabel(p.title)
    .replace(/\bneeds you$/i, "needs your input")
    .replace(/\bis done$/i, "finished");
  const detail = p.body?.trim();
  if (!agent) return { title, body: detail };

  const space = spaces().find((entry) => entry.id === agent.space);
  const tab = space?.tabs.find((entry) => entry.id === agent.tab);
  const workspace = cleanLabel(space?.name ?? agent.space_name);
  const tabName = cleanLabel(tab?.name ?? agent.tab_name);
  const namedTab = tab?.named ?? (tabName !== String(agent.tab_index));
  const task = namedTab && tabName !== workspace ? tabName : "";
  const pane = cleanLabel(agent.pane_name);
  const machine = cleanLabel(space?.machine);
  const place = [
    workspace && `${workspace} workspace`,
    tab && !namedTab && space.tabs.length > 1 && `tab ${tab.index}`,
    pane && pane !== task && pane !== workspace && `${pane} pane`,
  ].filter(Boolean).join(", ");
  const location = place ? `${place}${machine ? ` on ${machine}` : ""}` : machine && `On ${machine}`;
  const message = [workspace, space?.folder, task, pane, location].includes(detail) ? "" : detail;
  return { title, body: [task, message, location].filter(Boolean).join("\n") };
}

export default class SystemToast extends View {
  init(_props, cx) {
    if (checking()) return;
    const p = props() ?? {};
    cx.spawn(async () => {
      try {
        const opensAgent = p.action?.name === "agent.focus";
        const agent = opensAgent
          ? agents().find((entry) => entry.address === p.action.args?.terminal)
          : null;
        const { title, body } = opensAgent ? agentMessage(p, agent) : p;
        const icon = p.icon?.startsWith("/") ? p.icon : "herdr-app";
        const options = ["--app-name=Herdr", `--icon=${icon}`, "--hint=boolean:suppress-sound:true"];
        if (p.timeout > 0) options.push(`--expire-time=${Math.round(p.timeout)}`);
        await exec("setsid", ["-f", "sh", "-c", SEND, "herdr-toast",
          p.action?.name ?? "", JSON.stringify(p.action?.args ?? {}),
          opensAgent ? "Open agent" : "Open in Herdr",
          ...options, "--", title || "Herdr", body ?? ""]);
      } finally { closeOverlay(p.overlay); }
    });
  }

  render() { return div(); }
}
