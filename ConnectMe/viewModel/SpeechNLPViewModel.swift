//
//  SpeechNLPViewModel.swift
//  ConnectMe
//
//  Created by Sarubala on 01/03/24.
//

import Foundation
import CoreML
import SpeechToTextField

class SpeechNLPViewModel{
    
    var help : UIHelper?
    
    init(){
//        let path = URL(fileURLWithPath: "./ManyCommandModel.mlmodel")
        do{
            let mlmodel = try ManyCommandModel(configuration: MLModelConfiguration()).model
            help = UIHelper(mlmodel: mlmodel)
        }
        catch let error{
            print("\(error)cant load model")
        }
    }
    
    func recogniseSpeech(){
        help!.recogniseSpeech()
    }
}
