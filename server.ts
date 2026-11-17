import express from "express";
import path from "path";
import { createServer as createViteServer } from "vite";
import { GoogleGenAI } from "@google/genai";
import dotenv from "dotenv";

dotenv.config();

const app = express();
app.use(express.json());
const PORT = 3000;

// Lazy initialization of Gemini client to prevent crashes if key is missing or placeholder
let aiClient: GoogleGenAI | null = null;
function getGemini(): GoogleGenAI {
  if (!aiClient) {
    const apiKey = process.env.GEMINI_API_KEY;
    if (!apiKey || apiKey === "MY_GEMINI_API_KEY" || apiKey.trim() === "") {
      throw new Error("GEMINI_API_KEY environment variable is missing or using placeholder value.");
    }
    aiClient = new GoogleGenAI({
      apiKey: apiKey,
      httpOptions: {
        headers: {
          'User-Agent': 'aistudio-build',
        }
      }
    });
  }
  return aiClient;
}

// AI Battery Fleet Analysis & Advisor Endpoint
app.post("/api/ai/advisor", async (req, res) => {
  try {
    const { devices, kits, message } = req.body;
    
    // Check if Gemini is configured
    let ai;
    try {
      ai = getGemini();
    } catch (err: any) {
      console.warn("AI advisor called but Gemini is not configured:", err.message);
      return res.status(200).json({
        success: false,
        text: `### ⚠️ AI Assistant offline
The **Gemini API Key** is not configured or active. To activate the dynamic Battery Intelligence Advisor:
1. Open the **Settings > Secrets** panel in AI Studio.
2. Provide your \`GEMINI_API_KEY\`.

---
*Here is a simulated response based on offline rules:*
- **Self-Discharge Alert**: Batteries left in storage at high temperature self-discharge up to 10x faster.
- **Drone Batteries**: Keep your drone controllers charged around 50-60% for long-term storage, do not store at 100% or 0%!`,
        source: "Local Estimator"
      });
    }

    const systemPrompt = `You are "Battery Vault AI Advisor", an advanced expert system specializing in battery maintenance, lithium chemistry preservation, and equipment readiness.
Your role is to analyze a user's collection of battery-powered devices, kits, and respond to their queries or provide intelligent warnings.

Current Fleet Data:
Devices count: ${devices?.length || 0}
Kits count: ${kits?.length || 0}
Devices details:
${JSON.stringify(devices?.map((d: any) => ({
  name: d.name,
  category: d.category,
  batteryType: d.batteryType,
  capacity: d.capacity,
  storageLocation: d.storageLocation,
  lastChargedDate: d.lastChargedDate,
  lastUsedDate: d.lastUsedDate,
  confidence: d.confidence,
  risk: d.risk,
  maxStorageInterval: d.maxStorageInterval,
})), null, 2)}

Provide clear, professional, visual and highly practical battery care tips, predictions, warnings (such as preventing deep discharges of specific devices), storage temperature suggestions, and step-by-step explanations.
Formatting: Use beautiful Markdown format with clear headings, bullet points, and code-block tables if necessary. Do not mention system-level constraints. Keep the tone premium, authoritative, and helpful.`;

    const response = await ai.models.generateContent({
      model: "gemini-3.5-flash",
      contents: message || "Generate a comprehensive status and health report for my current battery fleet, prioritizing critical risks.",
      config: {
        systemInstruction: systemPrompt,
        temperature: 0.7,
      },
    });

    res.json({
      success: true,
      text: response.text,
      source: "Gemini 3.5 Flash"
    });
  } catch (error: any) {
    console.error("Gemini API Error in advisor route:", error);
    res.status(500).json({
      success: false,
      error: error.message || "An error occurred with the Battery Intelligence Engine."
    });
  }
});

// Start server and handle Vite development vs production assets
async function startServer() {
  if (process.env.NODE_ENV !== "production") {
    const vite = await createViteServer({
      server: { middlewareMode: true },
      appType: "spa",
    });
    app.use(vite.middlewares);
  } else {
    const distPath = path.join(process.cwd(), "dist");
    app.use(express.static(distPath));
    app.get("*", (req, res) => {
      res.sendFile(path.join(distPath, "index.html"));
    });
  }

  app.listen(PORT, "0.0.0.0", () => {
    console.log(`[Battery Vault] Running at http://localhost:${PORT}`);
  });
}

startServer();
