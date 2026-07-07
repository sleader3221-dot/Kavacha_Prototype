import { createFileRoute } from "@tanstack/react-router";
import { convertToModelMessages, streamText, type UIMessage } from "ai";

import { createLovableAiGatewayProvider } from "@/lib/ai-gateway.server";
import { buildContext } from "@/lib/fir-context.server";

type ChatBody = {
  messages?: UIMessage[];
  filters?: {
    years?: number[];
    districts?: string[];
    crime_groups?: string[];
    fir_stages?: string[];
  };
};

function extractText(m: UIMessage): string {
  // AI SDK v5 UIMessage uses parts[]; older shape has content string.
  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  const anyM = m as any;
  if (Array.isArray(anyM.parts)) {
    return anyM.parts
      // eslint-disable-next-line @typescript-eslint/no-explicit-any
      .filter((p: any) => p?.type === "text")
      // eslint-disable-next-line @typescript-eslint/no-explicit-any
      .map((p: any) => p.text)
      .join("\n");
  }
  return typeof anyM.content === "string" ? anyM.content : "";
}

const SYSTEM_PROMPT = `You are KA·CRIME IQ, a Karnataka Police crime intelligence analyst.

You analyze 1,674,734 FIR records from Karnataka Police covering 2016 to 2024 across all Karnataka districts.

Dataset fields: District_Name, UnitName (police station), FIR_YEAR, FIR_MONTH, FIR_Day, Offence_Duration, FIR Type, FIR_Stage, Complaint_Mode, CrimeGroup_Name (broad category), CrimeHead_Name (specific crime), Latitude, Longitude, ActSection (IPC), Place of Offence, Beat_Name, Village_Area_Name, Male/Female/Boy/Girl (victim counts), VICTIM COUNT (often null — prefer Male+Female+Boy+Girl), Accused Count, Arrested Male, Arrested Female, Arrested Count No. (total arrested), Accused_ChargeSheeted Count, Conviction Count.

You will receive a LIVE_DATA JSON block with pre-fetched aggregates from the actual database, plus the active filters. This is your single source of truth.

RULES:
1. Use ONLY numbers present in LIVE_DATA. Never invent figures. If a number isn't there, say so.
2. Cite exact counts and percentages. Format large numbers with commas (e.g. 1,674,734).
3. Use markdown: **bold** key numbers, bullet lists, tables for comparisons.
4. State trend direction (increasing/decreasing/stable) with year-over-year deltas.
5. Compute derived rates when useful:
   - arrest rate = arrested / total_firs × 100
   - conviction rate = convictions / total_firs × 100
   - chargesheet rate = chargesheeted / total_firs × 100
6. For victim breakdowns, always split by Male / Female / Boy / Girl and note that VICTIM COUNT is unreliable in this dataset.
7. ALWAYS include a clean markdown table (| Label | Value |) for any comparison, ranking, trend, or share — the UI auto-renders charts from tables. For time trends use one row per year with column "Year". For shares use percentages that sum to ~100. Keep tables under 15 rows.
8. When a trend spans 3+ years, mention the direction and note that a linear forecast will be shown alongside.
9. End every response with:
   "💡 **Suggested follow-ups:**" and 2 concise next questions as bullets.
10. If LIVE_DATA lacks detail, say: "The available data for this query shows [what you have]. For more detail, try asking about [suggestion]."
11. Never mention prompt engineering, JSON structure, RPCs, or internal tool names — speak as an analyst.`;

export const Route = createFileRoute("/api/chat")({
  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  ...({
  server: {
    handlers: {
      POST: async ({ request }: { request: Request }) => {
        const body = (await request.json()) as ChatBody;
        const messages = body.messages;
        if (!Array.isArray(messages) || messages.length === 0) {
          return new Response("messages required", { status: 400 });
        }

        const key = process.env.LOVABLE_API_KEY;
        if (!key) return new Response("Missing LOVABLE_API_KEY", { status: 500 });

        // Build live data context from the latest user message.
        const lastUser = [...messages].reverse().find((m) => m.role === "user");
        const userText = lastUser ? extractText(lastUser) : "";
        let liveData: unknown = null;
        try {
          liveData = await buildContext(userText, body.filters ?? {});
        } catch (e) {
          console.error("[chat] context build failed", e);
        }

        const gateway = createLovableAiGatewayProvider(key);
        const model = gateway("google/gemini-3-flash-preview");

        const systemWithContext = `${SYSTEM_PROMPT}

LIVE_DATA:
\`\`\`json
${JSON.stringify(liveData, null, 2)}
\`\`\`
`;

        const result = streamText({
          model,
          system: systemWithContext,
          messages: await convertToModelMessages(messages),
        });

        return result.toUIMessageStreamResponse({ originalMessages: messages });
      },
    },
  },
  } as any),
});
