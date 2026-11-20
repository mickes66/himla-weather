// Workerns ingång; allt annat ligger i handler.js (Workers tillåter bara
// handlers som export här, så konstanterna och testernas ingång bor där).
import { EmailMessage } from "cloudflare:email";

import { handle } from "./handler.js";

export default {
  fetch: (request, env, ctx) => handle(request, env, ctx, { EmailMessage }),
};
