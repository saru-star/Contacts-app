//
//  EditViewController.swift
//  ConnectMe
//
//  Created by Sarubala on 05/02/24.
//

import UIKit

class EditViewController: UIViewController {
    var contact :Contact?
    
    @IBOutlet weak var firstNameLabel: UILabel!
    @IBOutlet weak var lastNameLabel: UILabel!
    @IBOutlet weak var mobilenumberLabel: UILabel!
    @IBOutlet weak var profilePictureImageView: UIImageView!
    
    @IBOutlet weak var editButton: UIButton!
    override func viewDidLoad() {
        super.viewDidLoad()
        firstNameLabel.layer.masksToBounds = true
        lastNameLabel.layer.masksToBounds = true
        mobilenumberLabel.layer.masksToBounds = true
        firstNameLabel.layer.cornerRadius = 5
        lastNameLabel.layer.cornerRadius = 5
        mobilenumberLabel.layer.cornerRadius = 5
        self.view.backgroundColor = UIColor(patternImage: UIImage(named: "launchScreen")!)
        firstNameLabel.text = contact?.firstName ?? ""
        lastNameLabel.text = contact?.lastName ?? ""
        mobilenumberLabel.text = contact?.mobileNumber ?? ""
        profilePictureImageView.layer.cornerRadius = 120
        profilePictureImageView.contentMode = .scaleAspectFill
        if let myimg = UIImage(data: contact?.picture ?? Data()) {
            profilePictureImageView.image = myimg
        }
        editButton.tintColor = #colorLiteral(red: 0.6051732898, green: 0.409062624, blue: 0.1997931898, alpha: 0.8980392157)
    }
    
    @IBAction func editButtonTapped(_ sender: Any) {
        if let vc = self.storyboard?.instantiateViewController(withIdentifier: "AddViewController") as? AddViewController{
            vc.editableData = contact
            self.navigationController?.pushViewController(vc, animated:true)
        }
    }
    
    deinit {
        print("edit vc is deinitialised")
    }
}
