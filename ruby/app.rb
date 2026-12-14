require "sinatra"
require "json"
set :bind, "0.0.0.0"
set :port, 4567
get "/health" do
  content_type :json
  { service: "CODEVERSE Ruby", status: "ok" }.to_json
end
post "/average" do
  content_type :json
  payload = JSON.parse(request.body.read)
  values = payload.fetch("values")
  halt 400, { error: "values must be a non-empty array" }.to_json unless values.is_a?(Array) && !values.empty?
  numbers = values.map { |value| Float(value) }
  { average: numbers.sum / numbers.length, count: numbers.length }.to_json
rescue JSON::ParserError, KeyError, ArgumentError, TypeError
  halt 400, { error: "Send JSON with a numeric values array" }.to_json
end