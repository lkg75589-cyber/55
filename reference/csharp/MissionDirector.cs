using Godot;
using System.Collections.Generic;
using System.IO;
using System.Text.Json;

namespace EchoesOfArcadia;

[GlobalClass]
public partial class MissionDirector : Node
{
    private readonly HashSet<int> _restored = new();
    private readonly List<int> _route = new() { 1, 3, 2 };

    public override void _Ready()
    {
        string routePath = ProjectSettings.GlobalizePath("res://data/mission_route.json");
        if (!File.Exists(routePath))
            return;

        try
        {
            using JsonDocument document = JsonDocument.Parse(File.ReadAllText(routePath));
            if (document.RootElement.TryGetProperty("sequence", out JsonElement sequence)
                && sequence.ValueKind == JsonValueKind.Array)
            {
                var parsedRoute = new List<int>();
                foreach (JsonElement item in sequence.EnumerateArray())
                {
                    if (item.TryGetInt32(out int relayId))
                        parsedRoute.Add(relayId);
                }

                if (parsedRoute.Count > 0)
                {
                    _route.Clear();
                    _route.AddRange(parsedRoute);
                }
            }
        }
        catch (JsonException exception)
        {
            GD.PushWarning($"Mission route could not be read: {exception.Message}");
        }
    }

    public int RegisterRelay(int relayId)
    {
        if (_restored.Contains(relayId))
            return _restored.Count;

        if (GetNextRelayId() != relayId)
            return -1;

        _restored.Add(relayId);
        return _restored.Count;
    }

    public int GetNextRelayId()
    {
        foreach (int relayId in _route)
        {
            if (!_restored.Contains(relayId))
                return relayId;
        }

        return -1;
    }

    public int GetRestoredCount() => _restored.Count;

    public bool IsComplete() => _restored.Count == _route.Count;
}
