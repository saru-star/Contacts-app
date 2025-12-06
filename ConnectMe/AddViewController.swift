//
//  AddViewController.swift
//  ConnectMe
//
//  Created by Sarubala on 02/02/24.
//

import UIKit
import AVFoundation

class AddViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate, UITextFieldDelegate {
    var vm: ContactsDataViewModel?
    var SNvm: SpeechNLPViewModel?
    
    var editableData:Contact?
    var mySavableImage:Data = (UIImage(named: "defaultImage")?.pngData())!
    var synthesizer = AVSpeechSynthesizer()
    
    @IBOutlet weak var firstNameTextField: UITextField!
    @IBOutlet weak var lastNameTextField: UITextField!
    @IBOutlet weak var mobileNumberTextField: UITextField!
    @IBOutlet weak var profileImageView: UIImageView!
    @IBOutlet weak var backButton: UINavigationItem!
    @IBOutlet weak var saveButton: UINavigationItem!
    @IBOutlet weak var recordbtn: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        vm = ContactsDataViewModel()
        SNvm = SpeechNLPViewModel()
        
        self.view.backgroundColor = UIColor(patternImage: UIImage(named: "launchScreen")!)
        firstNameTextField.delegate = self
        lastNameTextField.delegate = self
        mobileNumberTextField.delegate = self 
        
        firstNameTextField.isAccessibilityElement = true
        firstNameTextField.accessibilityLabel = "first"
        lastNameTextField.accessibilityLabel = "last"
        mobileNumberTextField.accessibilityLabel = "mobile"
        
        profileImageView.layer.cornerRadius = 120
        profileImageView.contentMode = .scaleAspectFill
        profileImageView.image = UIImage(named: "defaultImage")
        if let data = editableData{
            firstNameTextField.text = data.firstName
            lastNameTextField.text = data.lastName
            mobileNumberTextField.text = data.mobileNumber
            profileImageView.image = UIImage(data: data.picture)
            mySavableImage = (profileImageView.image?.pngData())!
        }
        backButton.titleView?.backgroundColor = UIColor(#colorLiteral(red: 0.5914685683, green: 0.4084568365, blue: 0.3436663118, alpha: 1))
    
        recordbtn.layer.cornerRadius = 35
    }
    
//    MARK: - image picker
    @IBAction func imagePickerButton(_ sender: Any) {
        let picker = UIImagePickerController()
        picker.allowsEditing = true
        picker.delegate = self
        present(picker,animated: true)
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        guard let image=info[.editedImage] as? UIImage else {return}
        profileImageView?.image = image
        mySavableImage = image.pngData()!
        dismiss(animated: true)
    }

//    MARK: - buttons
    @IBAction func saveButtonTapped(_ sender:Any) {
        if(firstNameTextField.text!.isEmpty){
            let alert = UIAlertController(title: "Save Failed!", message: "Enter Firstname", preferredStyle: UIAlertController.Style.alert)
            speakResults("Firstname is empty")
            alert.addAction(UIAlertAction(title: "Ok", style: UIAlertAction.Style.default))
            self.present(alert,animated: true)
        }
        else if (lastNameTextField.text!.isEmpty){
            let alert = UIAlertController(title: "Save Failed!", message: "Enter Lastname", preferredStyle: UIAlertController.Style.alert)
            speakResults("Lastname is empty")
            alert.addAction(UIAlertAction(title: "Ok", style: UIAlertAction.Style.default))
            self.present(alert,animated: true)
        }
        else if (mobileNumberTextField.text!.isEmpty){
            let alert = UIAlertController(title: "Save Failed!", message: "Enter Mobilenumber", preferredStyle: UIAlertController.Style.alert)
            speakResults("Mobile number is empty")
            alert.addAction(UIAlertAction(title: "Ok", style: UIAlertAction.Style.default))
            self.present(alert,animated: true)
        }
        else if (mobileNumberTextField.text!.count != 10 || vm!.isNumber(number: mobileNumberTextField.text! ) == false){
            let alert = UIAlertController(title: "Save Failed", message: "Enter Valid MobileNumber", preferredStyle: UIAlertController.Style.alert)
            speakResults("mobile number must have ten numbers")
            alert.addAction(UIAlertAction(title: "Ok", style: UIAlertAction.Style.default))
            self.present(alert,animated: true)
        }
        else{
            
            vm!.addContacts(firstname: firstNameTextField.text!, lastname: lastNameTextField.text!, mobileNumber: mobileNumberTextField.text!, picture:mySavableImage, id: editableData?.id ?? UUID())
            
            self.performSegue(withIdentifier: "saveButtonUnwind", sender: self)
        }
    }
    @IBAction func recordSpeech(_ sender: Any) {
        SNvm?.recogniseSpeech()
    }
    
//    MARK: - textfield on tap style
    func textFieldDidBeginEditing(_ textField: UITextField) {
        if textField == firstNameTextField {
            firstNameTextField.layer.cornerRadius = 5
            firstNameTextField.layer.borderWidth = 2
            firstNameTextField.layer.borderColor = #colorLiteral(red: 0.3175123334, green: 0.214673847, blue: 0.1680915058, alpha: 1)
        }
        if textField == lastNameTextField {
            lastNameTextField.layer.cornerRadius = 5
            lastNameTextField.layer.borderWidth = 2
            lastNameTextField.layer.borderColor = #colorLiteral(red: 0.3175123334, green: 0.214673847, blue: 0.1680915058, alpha: 1)
        }
        if textField == mobileNumberTextField {
            mobileNumberTextField.layer.cornerRadius = 5
            mobileNumberTextField.layer.borderWidth = 2
            mobileNumberTextField.layer.borderColor = #colorLiteral(red: 0.3175123334, green: 0.214673847, blue: 0.1680915058, alpha: 1)
        }
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        firstNameTextField.layer.borderWidth = 0
        firstNameTextField.layer.borderColor = #colorLiteral(red: 0, green: 0, blue: 0, alpha: 1)
        lastNameTextField.layer.borderWidth = 0
        lastNameTextField.layer.borderColor = #colorLiteral(red: 0, green: 0, blue: 0, alpha: 1 )
        mobileNumberTextField.layer.borderWidth = 0
        mobileNumberTextField.layer.borderColor = #colorLiteral(red: 0, green: 0, blue: 0, alpha: 1)
    }
    
//    MARK: - text to speech
    func speakResults(_ msg: String){
        print("speaking")
        let utterance = AVSpeechUtterance(string: msg)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = 0.5
        utterance.volume = 3
        
        synthesizer.speak(utterance)
    }
    

//    MARK: - deinit
    deinit {
        print("addvc is deinitialised")
    }
}
