use std::path::PathBuf;

use crate::setup::download_assets;

pub async fn handle_sound_dir(home: PathBuf) -> anyhow::Result<()> {
    let mut sound_dir = home;
    sound_dir.push(".local/share/pomotimer/sounds");

    if !sound_dir.exists() {
        println!("Creating dir: {:?}", sound_dir);
        tokio::fs::create_dir_all(&sound_dir).await?;
    }

    // Check bell.mp3
    sound_dir.push("bell.mp3");

    let url = "https://raw.githubusercontent.com/pakeelz/pomotimer/main/assets/bell.mp3";
    handle_sound(&sound_dir, url).await?;

    // Check clink.mp3
    sound_dir.pop();
    sound_dir.push("clink.mp3");

    let url = "https://raw.githubusercontent.com/pakeelz/pomotimer/main/assets/clink.mp3";
    handle_sound(&sound_dir, url).await?;
    Ok(())
}

async fn handle_sound(sound_dir: &PathBuf, url: &str) -> anyhow::Result<()> {
    if !sound_dir.exists() {
        if let Some(basename) = sound_dir.iter().next_back() {
            println!("Downloading assets: {}", basename.to_string_lossy());
        }
        download_assets(url, sound_dir).await?;
    } else {
        let buf = tokio::fs::read(&sound_dir).await.unwrap();
        if !infer::audio::is_mp3(&buf) {
            if let Some(basename) = sound_dir.iter().next_back() {
                println!("Repairing assets: {}", basename.to_string_lossy());
            }
            download_assets(url, sound_dir).await?;
        }
    }
    Ok(())
}
