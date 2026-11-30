use std::{fs, process::Command};

#[test]
fn warming_an_empty_folder_uses_the_configured_cache() {
    let tmp = tempfile::tempdir().unwrap();
    let local = tmp.path().join("AppData");
    let home = tmp.path().join("DimasGTA6 空 é");
    let input = tmp.path().join("empty");
    fs::create_dir(&input).unwrap();

    let mut warm = Command::new(env!("CARGO_BIN_EXE_dimasgta6"));
    warm.current_dir(tmp.path())
        .args(["translate", "--warm", "all"])
        .arg(input)
        .env("LOCALAPPDATA", &local)
        .env("DIMASGTA6_HOME", &home)
        .env_remove("DIMASGTA6_CONFIG")
        .env_remove("DIMASGTA6_CACHE_DIR")
        .env_remove("DIMASGTA6_LOG_FILE");

    let output = warm.output().unwrap();
    assert!(output.status.success(), "{output:?}");
    assert!(home.join("cache/shaders").is_dir());
    assert!(!local.exists());

    let explicit = tmp.path().join("separate cache");
    let output = warm.env("DIMASGTA6_CACHE_DIR", &explicit).output().unwrap();
    assert!(output.status.success(), "{output:?}");
    assert!(explicit.join("shaders").is_dir());
    assert!(!local.exists());
}
