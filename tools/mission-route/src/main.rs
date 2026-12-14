use serde::{Deserialize, Serialize};
use std::{env, error::Error, fs, path::Path};

#[derive(Debug, Deserialize)]
struct Mission {
    mission_id: String,
    start_position: [f64; 3],
    relays: Vec<Relay>,
}

#[derive(Debug, Deserialize)]
struct Relay {
    id: u32,
    name: String,
    position: [f64; 3],
}

#[derive(Debug, Serialize)]
struct Route {
    mission_id: String,
    sequence: Vec<u32>,
    total_distance: f64,
    generated_by: &'static str,
}

fn distance(a: [f64; 3], b: [f64; 3]) -> f64 {
    let dx = a[0] - b[0];
    let dy = a[1] - b[1];
    let dz = a[2] - b[2];
    (dx * dx + dy * dy + dz * dz).sqrt()
}

fn main() -> Result<(), Box<dyn Error>> {
    let args: Vec<String> = env::args().collect();
    let input = args.get(1).map(String::as_str).unwrap_or("data/mission_manifest.json");
    let output = args.get(2).map(String::as_str).unwrap_or("data/mission_route.json");

    let mission: Mission = serde_json::from_str(&fs::read_to_string(input)?)?;
    if mission.relays.is_empty() {
        return Err("mission has no relays".into());
    }

    let mut remaining = mission.relays;
    let mut current = mission.start_position;
    let mut sequence = Vec::with_capacity(remaining.len());
    let mut total_distance = 0.0;

    while !remaining.is_empty() {
        let nearest_index = remaining
            .iter()
            .enumerate()
            .min_by(|(_, left), (_, right)| {
                distance(current, left.position)
                    .total_cmp(&distance(current, right.position))
                    .then_with(|| left.id.cmp(&right.id))
            })
            .map(|(index, _)| index)
            .ok_or("could not determine next relay")?;

        let next = remaining.remove(nearest_index);
        total_distance += distance(current, next.position);
        current = next.position;
        println!("Route node {:02}: {}", next.id, next.name);
        sequence.push(next.id);
    }

    let route = Route {
        mission_id: mission.mission_id,
        sequence,
        total_distance: (total_distance * 10.0).round() / 10.0,
        generated_by: "Rust mission-route",
    };

    let json = serde_json::to_string_pretty(&route)?;
    if let Some(parent) = Path::new(output).parent() {
        if !parent.as_os_str().is_empty() {
            fs::create_dir_all(parent)?;
        }
    }
    fs::write(output, json)?;
    println!("Wrote optimized route to {output}");
    Ok(())
}
