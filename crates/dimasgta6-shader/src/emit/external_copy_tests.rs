//! Optional output check for an externally supplied root-view copy program.
//! No title data lives here. The contract is two root descriptors (source,
//! destination) and constants (thread stride, reset bounds). Source dword 1
//! gives the number of 64-byte records after a 64-byte header.

use super::host::{Dispatch, Host, Root, View};
use crate::native::RootType;

/// An inactive instance must not dereference its deliberately unmapped
/// geometry pointer. All instance, header, centroid and output storage is
/// valid. This checks predication, not the full builder's output contract.
#[test]
fn external_instance_loader_skips_masked_geometry_on_card() {
    let Some(path) = std::env::var_os("DIMASGTA6_TEST_LOAD_INSTANCES") else { return };
    let bytes = std::fs::read(path).expect("external instance-loader container");
    let _one = super::valu_tests::ONE_AT_A_TIME.lock().unwrap_or_else(|e| e.into_inner());
    super::set_host_max_wave(32);
    super::set_host_nvidia(true);
    let hash = blake3::hash(&bytes).to_hex();
    let shader = super::with_program(&hash[..16], || super::translate(&bytes)).expect("translate instance loader");
    eprintln!("instance loader root data: {:?}", shader.user_data);
    assert!(shader.root_cbvs.is_empty());
    assert_eq!(shader.root_srvs, [super::SLOT_MEMORY]);
    assert_eq!(shader.root_uavs, [super::SLOT_FAULTS]);
    let mut validator = super::validator::Validator::load(super::validator::Validator::default_path().as_deref()).expect("DXIL validator");
    validator.validate(&mut shader.dxil.clone()).expect("instance loader validates");
    let bases = [0x1_0000_0000u64, 0x2_0000_0000, 0x3_0000_0000];
    // Root SRVs have no bounds: even deliberately unmapped addresses must
    // index allocated, zeroed directory entries rather than unrelated VRAM.
    let mut directory = vec![0u32; super::shader::MEMORY_PAGES as usize * 2];
    for (i, &base) in bases.iter().enumerate() {
        directory[(base >> 16) as usize * 2] = i as u32 + 1;
    }
    let put_address = |words: &mut [u32], at: usize, address: u64| {
        words[at] = address as u32;
        words[at + 1] = (address >> 32) as u32;
    };
    for (label, warp) in [("hardware", false), ("warp", true)] {
        let host = Host::new(warp).expect("instance-loader device");
        if warp {
            use windows::Win32::Graphics::Direct3D12::{D3D12_FEATURE_D3D12_OPTIONS1, D3D12_FEATURE_DATA_D3D12_OPTIONS1};
            let mut caps = D3D12_FEATURE_DATA_D3D12_OPTIONS1::default();
            // SAFETY: a live device and the correctly sized feature structure.
            unsafe { host.device.CheckFeatureSupport(D3D12_FEATURE_D3D12_OPTIONS1,
                (&raw mut caps).cast(), std::mem::size_of_val(&caps) as u32) }.expect("WARP wave capabilities");
            if caps.WaveLaneCountMax < 32 || caps.WaveLaneCountMin > 32 {
                eprintln!("WARP cannot execute this Wave32 translation (lanes {}..{}); hardware cases remain required", caps.WaveLaneCountMin, caps.WaveLaneCountMax);
                continue;
            }
        }
        let (root, pipeline) = host.compute_pipeline(&shader).expect("instance-loader pipeline");
        for (count, active) in [(0usize, false), (1, false), (31, false), (33, false), (1, true)] {
            for array_of_structs in [false, true] {
                let mut instances = vec![0u32; 16384];
                for i in 0..count {
                    let at = 256 + i * 16;
                    for axis in [0, 5, 10] { instances[at + axis] = 1f32.to_bits(); }
                    instances[at + 12] = i as u32 | if active { 0xff000000 } else { 0 };
                    put_address(&mut instances, at + 14, 0x10_0000_0000);
                    put_address(&mut instances, i * 2, bases[1] + (at * 4) as u64);
                }
                let mut scratch = vec![0u32; 16384];
                scratch[256..259].fill(f32::MAX.to_bits());
                scratch[259..262].fill((-f32::MAX).to_bits());
                let outputs = vec![0u32; 16384];
                let mut inputs = [0u32; 10];
                put_address(&mut inputs, 0, bases[0]);
                put_address(&mut inputs, 2, bases[1] + if array_of_structs { 1024 } else { 0 });
                put_address(&mut inputs, 4, bases[0] + 1024);
                inputs[6] = count as u32;
                inputs[7] = count as u32;
                inputs[8] = if array_of_structs { 16 } else { 0 };
                let mut constants = vec![0u32; shader.user_data_dwords() as usize];
                for u in &shader.user_data {
                    let address = bases[2] + u64::from(u.slot) * 16384;
                    constants[u.index as usize] = match u.root {
                        RootType::Constants if u.slot == 3 => inputs[u.dword as usize],
                        RootType::Other(super::USER_ROOT_ADDRESS) => address as u32,
                        RootType::Other(kind) if kind == super::USER_ROOT_ADDRESS + 1 => (address >> 32) as u32,
                        RootType::Other(super::USER_MEMORY_BASE | super::USER_VIEW_BIAS | super::USER_DISPATCH_THREADS_X) => 0,
                        _ => panic!("unhandled instance-loader input: {u:?}"),
                    };
                }
                let out = host.dispatch(&root, &pipeline, &Dispatch {
                    roots: vec![(0, Root::Constants(constants)),
                        (1, Root::Uav(vec![0; super::MEMORY_FAULT_WORDS as usize])),
                        (2, Root::View { srv: true, data: directory.clone() })],
                    views: &[View::RawUavData(&[0; 4]), View::RawUavData(&scratch),
                        View::RawUavData(&instances), View::RawUavData(&outputs)],
                    samplers: &[], groups: [2, 1, 1],
                }).expect("instance-loader dispatch");
                assert_eq!(out[2], instances, "{label}: instance inputs unchanged");
                let fault_pages: Vec<_> = out.last().unwrap()[..super::MEMORY_FAULTS as usize]
                    .iter().copied().filter(|&p| p != 0).collect();
                if active {
                    // A positive control prevents a dispatch that silently
                    // skips all lanes from passing the masked cases.
                    assert!(fault_pages.contains(&0x100000), "{label}: active geometry must fault on its unmapped page: {fault_pages:x?}");
                } else {
                    assert!(fault_pages.is_empty(), "{label}: count={count} AoS={array_of_structs}: unexpected pages {fault_pages:x?}");
                }
                if count == 0 { assert_eq!(out[3], outputs, "{label}: zero instances leave outputs alone"); }
                eprintln!("{label}: count={count}, active={active}, AoS={array_of_structs}: expected geometry fault behaviour");
            }
        }
    }
}

#[test]
fn external_spilled_root_copy_matches_reference_on_card() {
    let Some(path) = std::env::var_os("DIMASGTA6_TEST_ROOT_COPY") else { return };
    let bytes = std::fs::read(path).expect("external root-copy container");
    let _one = super::valu_tests::ONE_AT_A_TIME.lock().unwrap_or_else(|e| e.into_inner());
    super::set_host_max_wave(32);
    super::set_host_nvidia(true);
    let hash = blake3::hash(&bytes).to_hex();
    let shader = super::with_program(&hash[..16], || super::translate(&bytes)).expect("translate root copy");
    assert!(shader.root_cbvs.is_empty());
    assert_eq!(shader.root_srvs, [super::SLOT_MEMORY]);
    assert_eq!(shader.root_uavs, [super::SLOT_FAULTS]);
    eprintln!("root copy user data: {:?}", shader.user_data);
    let mut validator = super::validator::Validator::load(super::validator::Validator::default_path().as_deref()).expect("DXIL validator");
    validator.validate(&mut shader.dxil.clone()).expect("root copy validates");
    let source_base = 0x1_ffff_0000u64;
    let target_base = 0x3_0001_0000u64;
    let mut directory = vec![0u32; ((target_base >> 16) as usize + 2) * 2];
    for (base, copy) in [(source_base, 1u32), (target_base, 2)] {
        for page in 0..2usize {
            let entry = ((base >> 16) as usize + page) * 2;
            directory[entry] = copy;
            directory[entry + 1] = (page * 65536) as u32;
        }
    }
    for (label, warp) in [("hardware", false), ("warp", true)] {
        let host = Host::new(warp).expect("SM6.6 test device");
        let (root, pipeline) = host.compute_pipeline(&shader).expect("root copy pipeline");
        for (nodes, offset) in [(1usize, 0usize), (7, 64), (17, 0xffc0)] {
            for reset in [0u32, 1] {
                let first = offset / 4;
                let count = (64 + nodes * 64) / 4;
                let source_address = source_base + offset as u64;
                let target_address = target_base + offset as u64;
                let mut source: Vec<u32> = (0..32768u32).map(|i| i.wrapping_mul(0x1020305) ^ 0xa5c319e7).collect();
                source[first + 1] = nodes as u32;
                let target = vec![0xdeadbeef; source.len()];
                let mut expected = target.clone();
                expected[first..first + count].copy_from_slice(&source[first..first + count]);
                if reset != 0 {
                    expected[first + 4..first + 7].fill(0x7f7fffff);
                    expected[first + 7..first + 10].fill(0xff7fffff);
                }
                let mut constants = vec![0u32; shader.user_data_dwords() as usize];
                for u in &shader.user_data {
                    let address = match u.slot { 0 => source_address, 1 => target_address, _ => 0 };
                    constants[u.index as usize] = match u.root {
                        RootType::Constants if u.slot == 2 => match u.dword { 0 => 32, 1 => reset, _ => 0 },
                        RootType::Other(super::USER_ROOT_ADDRESS) => address as u32,
                        RootType::Other(kind) if kind == super::USER_ROOT_ADDRESS + 1 => (address >> 32) as u32,
                        RootType::Other(super::USER_MEMORY_BASE | super::USER_VIEW_BIAS | super::USER_DISPATCH_THREADS_X) => 0,
                        _ => panic!("unhandled root-copy input: {u:?}"),
                    };
                }
                let out = host.dispatch(&root, &pipeline, &Dispatch {
                    roots: vec![
                        (0, Root::Constants(constants)),
                        (1, Root::Uav(vec![0; super::MEMORY_FAULT_WORDS as usize])),
                        (2, Root::View { srv: true, data: directory.clone() }),
                    ],
                    views: &[View::RawUavData(&[0; 4]), View::RawUavData(&source), View::RawUavData(&target)],
                    samplers: &[], groups: [1, 1, 1],
                }).expect("root-copy dispatch");
                assert_eq!(out[1], source, "{label}: source unchanged");
                if let Some(i) = out[2].iter().zip(&expected).position(|(a, b)| a != b) {
                    panic!("{label}: nodes={nodes} offset={offset:#x} reset={reset}: word {i} got {:#x}, expected {:#x}", out[2][i], expected[i]);
                }
                assert!(out.last().unwrap().iter().all(|&v| v == 0), "{label}: no fault on fully mapped input");
                eprintln!("{label}: nodes={nodes}, offset={offset:#x}, reset={reset}: exact copy and sentinels passed");
            }
        }
    }
}
