import { v_flex } from "gpui-base";
import { shared, setShared } from "herdr";
import { SETTINGS_AGENTS, agentKey, agentOn, hasQuota } from "./usage-agents.js";
import { row, section, toggle } from "./settings-ui.js";

export function collectionSettings(t) {
  const agents = section(t, "Agents",
    "Choose which agents to read here and on connected machines. Turning an agent off pauses its online checks and keeps saved history.");
  for (const a of SETTINGS_AGENTS) {
    const on = agentOn(shared, a.id);
    const detail = hasQuota(a) ? `${a.files} · ${a.limit}` : `${a.files}. Usage only, no limit.`;
    agents.child(row(t, a.long, detail, toggle(t, `agent-${a.id}`, a.long, on,
      () => setShared(agentKey(a.id), !agentOn(shared, a.id))), a.id));
  }
  return v_flex().w_full().gap(22).child(agents);
}
