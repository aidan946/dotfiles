// Both settings hosts must invalidate in-flight work, even if the user
// switches back before the underlying dialog renders again.
const SIMPLE = "kitchen-usage.simpleMode";
const REVISION = "kitchen-usage.modeRevision";
export const simpleMode = shared => shared(SIMPLE) === true;
export const modeRevision = shared => Number(shared(REVISION)) || 0;
