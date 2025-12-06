//
//  SpeechUIHelper.swift
//  ConnectMe
//
//  Created by Sarubala on 01/03/24.
//

import Foundation
import UIKit
import AVFAudio
import Speech
import NaturalLanguage
import CoreML

var audioEngine = AVAudioEngine()

struct Command{
    var actions: String?
    var data: [MsgData]?
}
struct MsgData{
    var label: String
    var value: String
}

class UIHelp: NSObject, ObservableObject, SFSpeechRecognizerDelegate, SFSpeechRecognitionTaskDelegate {
    
    var mymodel : NLModel?
    var path : URL?
    
    var audioEngine :AVAudioEngine = AVAudioEngine()
    let speechRecogniser: SFSpeechRecognizer? = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    var request: SFSpeechAudioBufferRecognitionRequest?
    var recognitionTask :SFSpeechRecognitionTask?
    var bestAnswer :String = ""
    var isTaskEnded: Bool = true
    
    var sound = URL(fileURLWithPath: Bundle.main.path(forResource: "mic-start", ofType: "wav")!)
    var sound1 = URL(fileURLWithPath: Bundle.main.path(forResource: "mic-end", ofType: "wav")!)
    var audioPlayer1: AVAudioPlayer?
    var audioPlayer: AVAudioPlayer?
    
    init(mlmodel :MLModel){
        super.init()
        speechRecogniser?.delegate = self
        SFSpeechRecognizer.requestAuthorization { authStatus in
            switch authStatus{
            case .authorized:
                print("speech recogniser authorised")
            default:
                break
            }
        }
        
        switch AVAudioSession.sharedInstance().recordPermission {
            case .granted:
                print("Permission granted")
            case .denied:
                print("Permission denied")
            case .undetermined:
                print("Request permission here")
                AVAudioSession.sharedInstance().requestRecordPermission({ granted in
                    print(granted)
                })
            @unknown default:
                print("Unknown case")
            }
        do {
            try AVAudioSession.sharedInstance().setCategory(.playAndRecord, options: [.defaultToSpeaker])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Error setting up audio session: \(error.localizedDescription)")
        }
        
        
    }
    func setModel(path: URL){
        do{
//            let mlmodel = try MLModel(contentsOf: path)
            let mlmodel = try MultipleCommandModel(configuration: MLModelConfiguration()).model
            self.mymodel = try NLModel(mlModel: mlmodel)
        }
        catch let error{
            print(error)
        }
    }
    //    MARK: -Speech Recognition
    
    func recogniseSpeech(){
        stopListening()
        self.isTaskEnded = false
        try! audioPlayer = AVAudioPlayer(contentsOf: sound)
        audioPlayer?.play()
        request = SFSpeechAudioBufferRecognitionRequest()
        let node = audioEngine.inputNode
        let recordingFormat = node.outputFormat(forBus: 0)
        // check bad working of simulator
        if(node.inputFormat(forBus: 0).channelCount == 0){
            return
        }
        
        node.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat){ [weak self]
            buffer,_ in
            self?.request!.append(buffer)
        }
        
        guard let myRecogniser = speechRecogniser else{
            return
        }
        if !myRecogniser.isAvailable{
            return
        }
        audioEngine.prepare()
        do{
            try audioEngine.start()
        }
        catch let error{
            print(error)
        }
        recognitionTask = speechRecogniser?.recognitionTask(with: request!, resultHandler: { [weak self] result, error in
            
            var isFinal = false
            if let result = result{
                self?.bestAnswer = result.bestTranscription.formattedString
                isFinal = result.isFinal
                print("result is running \(isFinal)")
            }
            if isFinal{
                print("this is \(isFinal)")
                self?.stopListening()
            }
            else if error == nil{
                self?.restartTimer()
            }
            else if error != nil{
                print("error")
            }
            
        })
    }
    var timer:Timer?
    func stopListening(){
        
        if !isTaskEnded{
            try! audioPlayer1 = AVAudioPlayer(contentsOf: sound1)
            recognitionTask?.finish()
            recognitionTask?.cancel()
            recognitionTask = nil
            request!.endAudio()
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
            audioPlayer1!.play()
            print("taskended")
        }
        isTaskEnded = true
        fillField(message: bestAnswer)
    }
    
    func restartTimer(){
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 2, repeats: false) { [weak self] _ in
            self?.stopListening()
        }
    }
    
    
    func fillField(message: String){
        let msg = message.lowercased()
        var myValue:String = ""
        let customTagScheme = NLTagScheme("Scheme")
        let tagger = NLTagger(tagSchemes: [customTagScheme])
        tagger.string = msg
        tagger.setModels([mymodel!], forTagScheme: customTagScheme)
        var command = Command()
        
        tagger.enumerateTags(in: msg.startIndex..<msg.endIndex, unit: .word,
                             scheme: customTagScheme, options: .omitWhitespace) { tag, tokenRange  in
            if let tag = tag {
                print("\(msg[tokenRange]): \(tag.rawValue)")
                if tag.rawValue == "command"{
                    command.actions = String(msg[tokenRange])
                    command.data = []
                }
                else if tag.rawValue == "name"{
                    myValue = String(msg[tokenRange])
                }
                else if tag.rawValue == "label"{
                    if !myValue.isEmpty{
                        let data = MsgData(label: String(msg[tokenRange]), value: myValue)
                        command.data?.append(data)
                        myValue = ""
                    }
//                    if (msg[tokenRange].contains("first") || msg[tokenRange].contains("first name")){
//                        textField["firstName"] = myValue
//                    }
//                    else if (msg[tokenRange].contains("last") || msg[tokenRange].contains("last name")){
//                        textField["lastName"] = myValue
//                    }
//                    else if (msg[tokenRange].contains("mobilenumber") || msg[tokenRange].contains("mobile number") || msg[tokenRange].contains("number")){
//                        textField["mobileNumber"] = myValue
//                    }
                }
//                print(textField)
//                textField = textField
                print(command.data! as Any)
                accessibilityLabelsInSubviews(command :command)
            }
            return true
        }
    }

//    MARK: - getting accessibility labels of the current view
    func accessibilityLabelsInSubviews(command :Command)/* -> [String] */{
        
        let view = visibleViewController?.view
        // Recursively iterate over subviews
        func findLabels(view: UIView) {
            for subview in view.subviews {
                
                if let subview = subview as? UITextField{
                    for key in command.data ?? []{
                        if subview.accessibilityLabel == key.label {
                            subview.text = key.value
                        }
                    }
                }
                findLabels(view: subview)
            }
        }

        findLabels(view: view ?? UIView())
//        return labels
    }
    
    public var visibleViewController: UIViewController? {
        return getVisibleViewControllerFrom(UIApplication.shared.keyWindow?.rootViewController)
    }

    public func getVisibleViewControllerFrom(_ vc: UIViewController?) -> UIViewController? {
        if let nc = vc as? UINavigationController {
            return getVisibleViewControllerFrom(nc.visibleViewController)
        } else if let tc = vc as? UITabBarController {
            return getVisibleViewControllerFrom(tc.selectedViewController)
        } else {
            if let pvc = vc?.presentedViewController {
                return getVisibleViewControllerFrom(pvc)
            } else {
                return vc
            }
        }
    }
}
