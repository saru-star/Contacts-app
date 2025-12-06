//
//  ViewController.swift
//  ConnectMe
//
//  Created by Sarubala on 01/02/24.
//

import UIKit
import Speech
import AVFoundation

class ViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UISearchBarDelegate, SFSpeechRecognizerDelegate, SFSpeechRecognitionTaskDelegate{
    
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
    
    var vm:ContactsDataViewModel?
    var contactsData: [Contact]?
    var searchContactData: [Contact] = []
    var searching : Bool = false
    
    @IBOutlet weak var searchBar: UISearchBar!
    @IBOutlet weak var plusButton: UIBarButtonItem!
    @IBOutlet weak var contactsTableView: UITableView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        searchBar.delegate = self
        
        self.view.backgroundColor = UIColor(patternImage: UIImage(named: "launchScreen")!)
        vm=ContactsDataViewModel()
        contactsData = vm?.fetchAllContacts() ?? []
        contactsTableView.delegate = self
        contactsTableView.dataSource = self
        contactsTableView.reloadData()
        contactsTableView.backgroundColor = UIColor(patternImage: UIImage(named: "launchScreen")!)
        searchBar.showsBookmarkButton = true
        searchBar.setImage(UIImage(systemName: "mic"), for: .bookmark, state: [])
        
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
    
    override func viewWillAppear(_ animated: Bool) {
        contactsData = vm?.fetchAllContacts()
        searchContactData = (vm?.fetchAllContacts())!
        contactsTableView.reloadData()
    }
    
//    unwind to here
    @IBAction func saveButtonUnwind(_ sender :UIStoryboardSegue) {}
    
//  MARK: - button
    @IBAction func addNewContactTapped(_ sender: Any) {
        searchBar.endEditing(true)
        let controller = AddViewController()
        navigationController?.pushViewController(controller, animated: true)
    }
    
//    MARK: - tableview operations
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if searching{
            return searchContactData.count
        }
        return contactsData!.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ContactCell", for: indexPath) as! MainContactCell
        let contact:Contact
        if searching && !searchContactData.isEmpty{
            contact = searchContactData[indexPath.row]
        }else{
            contact = contactsData![indexPath.row]
        }
        cell.profileName.text = contact.firstName
        cell.profilePicture.layer.cornerRadius = 40
        cell.profilePicture.contentMode = .scaleAspectFill
        cell.profilePicture.image = UIImage(data: contact.picture)

        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if let vc = self.storyboard?.instantiateViewController(withIdentifier: "EditViewController") as? EditViewController {
            let contact:Contact
            if searching && !searchContactData.isEmpty{
                contact = searchContactData[indexPath.row]
            }else{
                contact = contactsData![indexPath.row]
            }
            vc.contact = contact
            self.navigationController?.pushViewController(vc, animated:true)
        }
    }

    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete{
            tableView.beginUpdates()
            vm?.deleteDataWithIndexPath(index: indexPath.row)
            contactsData?.remove(at: indexPath.row)
            
            vm?.reload()
            contactsData = vm?.fetchAllContacts()
            tableView.deleteRows(at: [indexPath], with: .fade)
            
            tableView.endUpdates()
        }
    }
    func tableView(_ tableView: UITableView, editingStyleForRowAt indexPath: IndexPath) -> UITableViewCell.EditingStyle {
        return .delete
    }
    
//    MARK: - search bar operations
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        searchContactData = contactsData!.filter({($0.firstName.lowercased()).contains(searchText.lowercased()) || searchText.isEmpty})
        searching = true
        contactsTableView.reloadData()
    }

    func searchBarBookmarkButtonClicked(_ searchBar: UISearchBar) {
        searchBar.becomeFirstResponder()
        searching = true
        searchBar.text = ""
        searchBar.searchTextField.text = ""
        recogniseSpeech()
    }
    
    func searchBar(_ searchBar: UISearchBar, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        bestAnswer = ""
        return true
    }
//    MARK: - speech recognition
    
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
                self?.fillField(message: self!.bestAnswer)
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
        
    }
    
    func restartTimer(){
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 2, repeats: false) { [weak self] _ in
            self?.stopListening()
        }
    }
    
    func fillField(message: String) {
        
        searchBar.becomeFirstResponder()
        searching = true
        searchBar.delegate?.searchBar?(searchBar, textDidChange: message)
        searchBar.searchTextField.text = message
        searchBar.text = message
    }
//    MARK: - deinit
    deinit {
        print("viewController is deinitialised")
    }
    
}


