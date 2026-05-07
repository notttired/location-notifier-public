//
//  AlarmService.swift
//  location-notifier
//
//  Created by Max on 2026-02-04.
//

import AVFoundation
import AudioToolbox
import OSLog


@Observable
class AudioManager {
    var audioPlayer: AVAudioPlayer?

    func play_alarm(sound: AlarmSound = .alarm) {
        Log.audio.info("Playing alarm sound: \(sound.fileName)")
        let audioSession = AVAudioSession.sharedInstance()
        configureAudioSession(audioSession: audioSession)

        do {
            try audioSession.setActive(true)

            guard let url = Bundle.main.url(forResource: sound.fileName, withExtension: "wav") else {
                Log.audio.error("Alarm sound file not found: \(sound.fileName).wav")
                return
            }

            let audioPlayer = try AVAudioPlayer(contentsOf: url)
            self.audioPlayer = audioPlayer

            audioPlayer.numberOfLoops = 0
            audioPlayer.volume = 1.0
            audioPlayer.play()

        } catch {
            Log.audio.error("Error playing alarm: \(error.localizedDescription)")
        }
    }

    func stop_alarm() {
        Log.audio.info("Stopping alarm playback")
        self.audioPlayer?.stop()
    }
}

func configureAudioSession(audioSession: AVAudioSession) {
    do {
        try audioSession.setCategory(
            AVAudioSession.Category.playback,
            mode: AVAudioSession.Mode.default,
            options: [
                AVAudioSession.CategoryOptions.duckOthers,
            ]
        )
    } catch {
        Log.audio.error("Error configuring audio session: \(error.localizedDescription)")
    }
}
