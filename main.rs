// Rust: safe score normalization component
pub fn normalize_score(score: i32) -> u8 {
    score.clamp(0, 100) as u8
}
#[cfg(test)]
mod tests {
    use super::normalize_score;
    #[test] fn clamps_values() {
        assert_eq!(normalize_score(-4), 0);
        assert_eq!(normalize_score(130), 100);
        assert_eq!(normalize_score(72), 72);
    }
}
