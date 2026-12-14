// JavaScript: browser interaction and API gateway client
const API_BASE = window.CODEVERSE_API || "http://localhost:8080";
async function submitStudent(name) {
  if (!name.trim()) throw new Error("Student name is required");
  const response = await fetch(API_BASE + "/api/students", {
    method:"POST", headers:{"Content-Type":"application/json"},
    body:JSON.stringify({name:name.trim()})
  });
  if (!response.ok) throw new Error("API request failed: " + response.status);
  return response.json();
}
window.Codeverse = { submitStudent };
