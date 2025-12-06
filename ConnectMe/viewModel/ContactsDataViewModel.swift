//
//  ContactsDataViewModel.swift
//  ConnectUs
//
//  Created by Sarubala on 30/01/24.
//

import Foundation
import CoreData
import UIKit
struct Contact:Codable,Hashable{
    var firstName:String
    var lastName:String
    var mobileNumber:String
    var id:UUID
    var picture:Data
}

class ContactsDataViewModel: ObservableObject{
    private var appDelegate: AppDelegate?
    var tempContactData :[Contact] = []
    var savedContactData :[Contacts] = []
    var singleContactData :Contact?
    init(){
        
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
            return
            }
                    
        self.appDelegate = appDelegate
        tempContactData = fetchAllContacts()
    }
    
    func reload(){
        tempContactData = fetchAllContacts()
    }
    
    func fetchAllContacts()->[Contact]{
        savedContactData = appDelegate!.fetchContacts()
        var tempContactData:[Contact] = []
        for contact in savedContactData{
            let con = Contact(firstName: contact.firstName ?? "", lastName: contact.lastName ?? "", mobileNumber: contact.mobileNumber ?? "", id: contact.id ?? UUID(), picture: Data(contact.picture!))
            tempContactData.append(con)
        }
        return tempContactData
    }
    
    func setContactTextField(mobileNumber :String)->Contact{
        let contact = appDelegate!.fetchContactByMobile(mobileNumber: mobileNumber)
        let singleContactData = Contact(firstName: (contact?.firstName)!, lastName: (contact?.lastName)!, mobileNumber: (contact?.mobileNumber)!, id: contact?.id ?? UUID(), picture: (contact?.picture)!)
        return singleContactData
    }
    
    func addContacts(firstname:String,lastname:String,mobileNumber:String,picture:Data, id:UUID){
        if let con = appDelegate!.fetchContactById(id: id){
            con.firstName = firstname
            con.lastName = lastname
            con.mobileNumber = mobileNumber
            con.picture = picture
        } else {
            let newContact = Contacts(context: appDelegate!.persistentContainer.viewContext)
            newContact.firstName = firstname
            newContact.lastName = lastname
            newContact.mobileNumber=mobileNumber
            newContact.id = UUID()
            newContact.picture = picture
        }
        appDelegate!.saveData()
        tempContactData = fetchAllContacts()
    }
    
    func deleteData(at offsets:IndexSet){
        for index in offsets {
            let contactToRemove = savedContactData[index].id!
            let object:Contacts = appDelegate!.fetchContactById(id: contactToRemove)!
            appDelegate!.deleteEntity(object)
        }
        appDelegate!.saveData()
       
    }
    
    func deleteDataWithIndexPath(index: Int){
        let contactToRemove = savedContactData[index].id!
        let object = appDelegate!.fetchContactById(id: contactToRemove)!
        appDelegate!.deleteEntity(object)
        appDelegate!.saveData()
    }
    
    func isNumber(number:String)->Bool{
        for c in number{
            if c.isNumber{
                continue
            }
            return false
        }
        return true
    }
}
