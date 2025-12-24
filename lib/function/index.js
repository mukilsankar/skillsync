const functions = require("firebase-functions");
const fetch = require("node-fetch");

exports.geminiChat = functions.https.onRequest(async (req, res) => {
  try {
    const userMessage = req.body.message;

    const response = await fetch(
      "https://generativelanguage.googleapis.com/v1/models/gemini-pro:generateContent?key=AIzaSyDvlNnjSzAD0VaAObZXfQq92R-eWGaEdpQ",
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          contents: [
            {
              role: "user",
              parts: [{ text: userMessage }]
            }
          ]
        })
      }
    );

    const data = await response.json();
    const reply =
      data.candidates?.[0]?.content?.parts?.[0]?.text ??
      "No response from AI";

    res.json({ reply });
  } catch (e) {
    res.status(500).json({ error: "AI unavailable" });
  }
});
