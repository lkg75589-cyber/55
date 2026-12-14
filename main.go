// Go: lightweight service for readiness checks
package main
import (
  "encoding/json"
  "log"
  "net/http"
)
func main() {
  http.HandleFunc("/health", func(w http.ResponseWriter, r *http.Request) {
    w.Header().Set("Content-Type", "application/json")
    json.NewEncoder(w).Encode(map[string]string{"service":"go-worker","status":"ok"})
  })
  log.Fatal(http.ListenAndServe(":8090", nil))
}
