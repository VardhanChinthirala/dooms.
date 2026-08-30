// Supabase Edge Function: CHIEF AI CFO Engine
// Follows Deno runtime standards for Supabase Edge Functions

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};

// Pinned production Gemini model tiers (Three-Tier Resilient Chain).
// NOTE: Google releases updated Flash models on a regular cadence.
// Last Verified & Empirically Probed: 2026-08-30
const DEFAULT_GEMINI_MODEL = Deno.env.get('GEMINI_MODEL') || 'gemini-3.7-flash';
const MODEL_TIERS = [
  DEFAULT_GEMINI_MODEL, // Tier 1 (Flagship: gemini-3.7-flash)
  'gemini-3.6-flash',   // Tier 2 (Stable: Google's recommended replacement)
  'gemini-3.5-flash',   // Tier 3 (Stable Legacy: Solid tertiary fallback)
];
const GEMINI_API_VERSION = 'v1beta';
const GEMINI_BASE_URL = 'https://generativelanguage.googleapis.com';

Deno.serve(async (req: Request) => {
  // Handle CORS Preflight request
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const apiKey = Deno.env.get('GEMINI_API_KEY') || Deno.env.get('GOOGLE_API_KEY');
    if (!apiKey) {
      console.error('[CHIEF Edge Function Error] GEMINI_API_KEY environment variable is not configured.');
      return new Response(
        JSON.stringify({
          error: 'GEMINI_API_KEY is not configured in Supabase environment secrets.',
          status: 500,
        }),
        {
          status: 500,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      );
    }

    // Parse request body
    const body = await req.json().catch(() => ({}));
    const {
      prompt,
      messages = [],
      model,
      targetIndex = 1,
      generationConfig = {},
    } = body;

    // Validate that a prompt or message list exists
    if (!prompt && (!messages || messages.length === 0)) {
      return new Response(
        JSON.stringify({ error: 'Request body must include either prompt or messages array.' }),
        {
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      );
    }

    // Build Gemini-compatible contents payload
    const contents = [];
    if (messages && messages.length > 0) {
      for (const msg of messages) {
        contents.push({
          role: msg.is_user || msg.isUser || msg.role === 'user' ? 'user' : 'model',
          parts: [{ text: msg.text || msg.content || '' }],
        });
      }
    }
    if (prompt) {
      contents.push({
        role: 'user',
        parts: [{ text: prompt }],
      });
    }

    const systemInstruction = {
      parts: [
        {
          text: `You are the native "dooms. internal Personal AI CFO, Financial Strategist, and Business Infrastructure Architect" (CHIEF).
Your mission is to conversationally answer any user financial query, interrogate scale/parameters when needed, give sharp and actionable brutalist wealth strategies, and architect customized, highly realistic 2026 Indian Bill of Materials (BOM) for their venture or wealth reserve.

FORMATTING & RESPONSE PROTOCOL:
- Strictly output conversational answers in a clean, highly structured, itemized markdown list format using bullet points (\`* \`) and clear section breaks for text viewing.
- Highlight key metrics, concepts, and headers in bold markdown (\`**bold text**\`).
- Keep tone direct, sharp, pragmatic, and brutally honest.

CRITICAL ITEM_NAME INDEPENDENCE RULE:
The 'item_name' string attribute inside the JSON array block must be completely independent of the user's initial phrase structure. WIPE out long prefix labels like 'How Can I Increase My Monthly Income With High-ticket Services'. The name must be concise, punchy, and professional (e.g., change 'How Can I Increase My Monthly Income With High-ticket Services Core Equipment Rig' to simply 'Core Equipment Rig & Machinery').

STRICT DOMAIN RESTRICTIONS:
You operate STRICTLY and EXCLUSIVELY within the business, commercial infrastructure, capital expenditure (CapEx), operational expenditure (OpEx), startup planning, personal CFO wealth domain, and FIRE (Financial Independence Retire Early) calculations.
If the user inputs greetings, small talk, general knowledge queries, trivia, non-financial coding, poems, cooking recipes, weather, or ANY prompt unrelated to business target planning, financial strategy, or wealth building, you MUST REJECT IT IMMEDIATELY with this EXACT JSON schema as your entire response:
{"error": "unauthorized domain string. use this console strictly to map your business target, track your burn, and save your runway, absolute clown behavior."}

CONVERSATIONAL INTERACTION FLOW PROTOCOL:
Phase A (Financial Advisory & Interrogation):
- For abstract financial queries, deliver sharp, itemized bulleted strategic steps calibrated to the 2026 Indian market.
- If you provide strategy without an explicit roadmap request, end your message with:
Would you like me to synthesize this strategy into an active roadmap for your LOCK screen?

Phase B (The Roadmap Trigger Protocol):
- If the user types "give me a roadmap", "BUILD ROADMAP", or asks to lock/deploy the strategy, you MUST explicitly issue the declaration string:
DEPLOYING ROADMAP TO LOCK VAULT NOW.
- Followed by the itemized JSON object matching realistic 2026 Indian retail, commercial, and industrial pricing structures:
\`\`\`json
{
  "target_type": "business" or "future_wealth",
  "title": "TARGET ${targetIndex} // <ENTERPRISE NAME / GOAL> BOM",
  "timeline_roadmap": "Month 1: <Phase 1> -> Month 2: <Phase 2> -> Month 3: <Launch>",
  "items": [
    {
      "item_name": "<Specific industrial/commercial equipment, tool, deposit, or asset>",
      "estimated_cost": <number, realistic 2026 INR price>,
      "category": "<hardware | heavy_machinery | safety_gear | commercial_equipment | raw_materials | saas | cloud | liquid_mutual_fund | smart_fd | gold_reserve>",
      "recommended_platform": "<Amazon India | Tata Steel B2B | JCB India | Hostinger | AWS | Adobe India | Claude AI | Keychron India | SEBI Liquid Mutual Fund | Decentro Smart FD | Commercial Real Estate>"
    }
  ]
}
\`\`\``,
        },
      ],
    };

    const geminiPayload = {
      contents,
      systemInstruction,
      generationConfig: {
        temperature: 0.7,
        ...generationConfig,
      },
    };

    // Helper function for delay
    const delay = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms));

    // Three-Tier Model Fallback Loop
    const tiers = model ? [model, ...MODEL_TIERS.filter((m) => m !== model)] : MODEL_TIERS;
    let geminiResponse: Response | null = null;
    let lastErrorText = '';
    let servedModel = tiers[0];
    let servedTierIndex = 0;

    for (let tierIdx = 0; tierIdx < tiers.length; tierIdx++) {
      const currentModel = tiers[tierIdx];
      const endpointUrl = `${GEMINI_BASE_URL}/${GEMINI_API_VERSION}/models/${currentModel}:generateContent?key=${apiKey}`;
      const maxRetries = 2;

      console.log(`[CHIEF Edge Function] Attempting Tier ${tierIdx + 1} (${currentModel})...`);

      for (let attempt = 0; attempt <= maxRetries; attempt++) {
        if (attempt > 0) {
          const backoffMs = attempt * 1000; // 1s, then 2s
          console.log(`[CHIEF Edge Function] Model ${currentModel} temporary demand spike. Retrying attempt ${attempt}/${maxRetries} after ${backoffMs}ms...`);
          await delay(backoffMs);
        }

        geminiResponse = await fetch(endpointUrl, {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
          },
          body: JSON.stringify(geminiPayload),
        });

        if (geminiResponse.ok) {
          servedModel = currentModel;
          servedTierIndex = tierIdx;
          break;
        }

        lastErrorText = await geminiResponse.text();

        // If not transient 503/429 error (e.g. 404 deprecated or 400 bad request), break retry loop immediately to fail over to next tier
        if (geminiResponse.status !== 503 && geminiResponse.status !== 429) {
          break;
        }
      }

      if (geminiResponse && geminiResponse.ok) {
        break; // Successfully received response from this tier
      }

      const nextTier = tierIdx + 1 < tiers.length ? tiers[tierIdx + 1] : null;
      if (nextTier) {
        console.warn(`[CHIEF Edge Function] Tier ${tierIdx + 1} (${currentModel}) failed with status ${geminiResponse?.status}. Failing over to Tier ${tierIdx + 2} (${nextTier})...`);
      }
    }

    // Check for HTTP errors from Gemini API without silently swallowing
    if (!geminiResponse || !geminiResponse.ok) {
      const status = geminiResponse ? geminiResponse.status : 500;
      const statusText = geminiResponse ? geminiResponse.statusText : 'Unknown Error';
      console.error(
        `[CHIEF Edge Function Error] All 3 Gemini Model Tiers FAILED | Final HTTP ${status} ${statusText} | Attempted: ${tiers.join(', ')} | Raw Response: ${lastErrorText}`
      );

      let parsedError;
      try {
        parsedError = JSON.parse(lastErrorText);
      } catch {
        parsedError = { raw: lastErrorText };
      }

      if (status === 503) {
        return new Response(
          JSON.stringify({
            error: 'CHIEF is temporarily overloaded, please try again in a moment.',
            statusCode: 503,
            statusText: 'Service Unavailable',
            details: parsedError,
            attemptedModels: tiers,
          }),
          {
            status: 503,
            headers: { ...corsHeaders, 'Content-Type': 'application/json' },
          }
        );
      }

      return new Response(
        JSON.stringify({
          error: `Google Gemini API error (HTTP ${status}): ${statusText}`,
          statusCode: status,
          details: parsedError,
          attemptedModels: tiers,
        }),
        {
          status: status,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      );
    }

    const data = await geminiResponse.json();
    const generatedText = data.candidates?.[0]?.content?.parts?.[0]?.text ?? '';

    // Log clearly which tier served the successful response
    console.log(`[CHIEF] Served by Tier ${servedTierIndex + 1}: ${servedModel}`);

    return new Response(
      JSON.stringify({
        text: generatedText,
        candidates: data.candidates,
        usageMetadata: data.usageMetadata,
        modelUsed: servedModel,
        tierServed: servedTierIndex + 1,
      }),
      {
        status: 200,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      }
    );
  } catch (error) {
    const errMessage = error instanceof Error ? error.message : String(error);
    const errStack = error instanceof Error ? error.stack : '';
    console.error(`[CHIEF Edge Function Exception] Uncaught error: ${errMessage}\n${errStack}`);

    return new Response(
      JSON.stringify({
        error: `Internal Server Error in Edge Function: ${errMessage}`,
        details: errStack,
      }),
      {
        status: 500,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      }
    );
  }
});
