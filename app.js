// CODEVERSE browser client. Set window.CODEVERSE_API to the public HTTPS API URL when deployed.
const API_BASE = (window.CODEVERSE_API || "").replace(/\/$/, "");
async function submitStudent(name) {
  if (!API_BASE) throw new Error("API address has not been configured yet");
  if (!name || !name.trim()) throw new Error("Student name is required");
  const response = await fetch(API_BASE + "/api/students", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ name: name.trim() })
  });
  const data = await response.json().catch(() => ({}));
  if (!response.ok) throw new Error(data.error || ("HTTP " + response.status));
  return data;
}
window.Codeverse = { submitStudent };
