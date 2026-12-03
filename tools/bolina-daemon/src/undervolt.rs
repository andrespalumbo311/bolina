use std::fs::{File, OpenOptions};
use std::os::unix::fs::FileExt;

const MSR_PATH: &str = "/dev/cpu/0/msr";
const MSR_OC_MAILBOX: u64 = 0x150;
const MIN_SAFE_MV: i32 = -200;
const MAX_SAFE_MV: i32 = 50;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[repr(u8)]
pub enum Plane {
    Core = 0,
    Gpu = 1,
    Cache = 2,
    SystemAgent = 3,
}

impl Plane {
    pub fn name(self) -> &'static str {
        match self {
            Plane::Core => "Core",
            Plane::Gpu => "GPU",
            Plane::Cache => "Cache",
            Plane::SystemAgent => "SystemAgent",
        }
    }
}

/// Converts millivolts to Intel OC mailbox 1/1.024 mV units, enforcing safety bounds.
pub fn mv_to_units(mv: i32) -> Result<i32, String> {
    if !(MIN_SAFE_MV..=MAX_SAFE_MV).contains(&mv) {
        return Err(format!(
            "Voltage offset {} mV outside safe bounds ({}..={} mV)",
            mv, MIN_SAFE_MV, MAX_SAFE_MV
        ));
    }
    Ok((mv as f64 * 1.024).round() as i32)
}

/// Converts 1/1.024 mV units back to millivolts.
pub fn units_to_mv(units: i32) -> f64 {
    units as f64 / 1.024
}

/// Encodes an MSR 0x150 read command for the specified voltage plane.
pub fn encode_read_cmd(plane: Plane) -> u64 {
    0x8000_0010_0000_0000_u64 | ((plane as u64) << 40)
}

/// Encodes an MSR 0x150 write command for the specified voltage plane and 1/1.024 mV units.
pub fn encode_write_cmd(plane: Plane, units: i32) -> u64 {
    let encoded_offset = ((units as u64) & 0x7FF) << 21;
    0x8000_0011_0000_0000_u64 | ((plane as u64) << 40) | encoded_offset
}

/// Extracts and sign-extends the 11-bit voltage offset from an MSR 0x150 response.
pub fn decode_offset_units(msr_val: u64) -> i32 {
    let raw = ((msr_val >> 21) & 0x7FF) as i32;
    if raw & 0x400 != 0 {
        raw - 2048
    } else {
        raw
    }
}

fn read_plane(msr: &File, plane: Plane) -> Result<i32, String> {
    let cmd = encode_read_cmd(plane).to_le_bytes();
    msr.write_all_at(&cmd, MSR_OC_MAILBOX)
        .map_err(|e| format!("Failed writing read cmd for {}: {}", plane.name(), e))?;

    let mut buf = [0u8; 8];
    msr.read_exact_at(&mut buf, MSR_OC_MAILBOX)
        .map_err(|e| format!("Failed reading MSR 0x150 for {}: {}", plane.name(), e))?;

    Ok(decode_offset_units(u64::from_le_bytes(buf)))
}

fn apply_plane(msr: &File, plane: Plane, mv: i32) -> Result<(), String> {
    let target_units = mv_to_units(mv)?;
    let cmd = encode_write_cmd(plane, target_units).to_le_bytes();
    msr.write_all_at(&cmd, MSR_OC_MAILBOX)
        .map_err(|e| format!("Failed writing {} mV to {}: {}", mv, plane.name(), e))?;

    let actual_units = read_plane(msr, plane)?;
    if actual_units != target_units {
        return Err(format!(
            "{} verification mismatch: wrote {} units ({} mV), read back {} units ({:.1} mV) — BIOS may have locked MSR 0x150",
            plane.name(),
            target_units,
            mv,
            actual_units,
            units_to_mv(actual_units)
        ));
    }

    println!(
        "[undervolt] {}: {:+.1} mV ({} units) verified",
        plane.name(),
        units_to_mv(actual_units),
        actual_units
    );
    Ok(())
}

/// Reads or applies Intel CPU/GPU/Cache/SA undervolt offsets via MSR 0x150.
pub fn run_undervolt(
    core: Option<i32>,
    cache: Option<i32>,
    gpu: Option<i32>,
    sa: Option<i32>,
    read_only: bool,
) -> Result<(), String> {
    let msr = OpenOptions::new()
        .read(true)
        .write(true)
        .open(MSR_PATH)
        .map_err(|e| format!("Cannot open {} (ensure 'msr' module is loaded and running as root): {}", MSR_PATH, e))?;

    if read_only || (core.is_none() && cache.is_none() && gpu.is_none() && sa.is_none()) {
        for plane in [Plane::Core, Plane::Gpu, Plane::Cache, Plane::SystemAgent] {
            let units = read_plane(&msr, plane)?;
            println!(
                "[undervolt] {}: {:+.1} mV ({} units)",
                plane.name(),
                units_to_mv(units),
                units
            );
        }
        return Ok(());
    }

    let targets = [
        (Plane::Core, core),
        (Plane::Cache, cache),
        (Plane::Gpu, gpu),
        (Plane::SystemAgent, sa),
    ];

    for (plane, maybe_mv) in targets {
        if let Some(mv) = maybe_mv {
            apply_plane(&msr, plane, mv)?;
        }
    }

    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_mv_to_units_and_bounds() {
        assert_eq!(mv_to_units(0).unwrap(), 0);
        assert_eq!(mv_to_units(-75).unwrap(), -77);
        assert_eq!(mv_to_units(-40).unwrap(), -41);
        assert!(mv_to_units(-250).is_err());
        assert!(mv_to_units(100).is_err());
    }

    #[test]
    fn test_encode_decode_roundtrip() {
        for (plane, mv) in [
            (Plane::Core, -75),
            (Plane::Cache, -75),
            (Plane::Gpu, -40),
            (Plane::SystemAgent, 0),
            (Plane::Core, 15),
        ] {
            let units = mv_to_units(mv).unwrap();
            let cmd = encode_write_cmd(plane, units);
            assert_eq!(decode_offset_units(cmd), units);
        }
    }

    #[test]
    fn test_known_encoding_minus_5_units() {
        // -5 units in 11-bit two's complement is 0x7FB; shifted by 21 bits = 0xFF600000
        let cmd = encode_write_cmd(Plane::Core, -5);
        assert_eq!(cmd, 0x8000_0011_FF60_0000);
        assert_eq!(decode_offset_units(cmd), -5);
    }
}
