import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:together_chat_aap/data/models/user_model.dart';
import 'package:together_chat_aap/data/services/base_repository.dart';

class ContactRepository extends BaseRepository {
  var firestore;

  String get currentUserId => FirebaseAuth.instance.currentUser?.uid ?? "";

 Future<bool> requestContactsPermission () async {
   return await FlutterContacts.requestPermission();
 }
 Future<List<Map<String,dynamic>>> getRegisteredContacts() async {
  try{
   final contacts = await FlutterContacts.getContacts(
    withProperties: true,
    withPhoto: true,
   );
   final phoneNumber = contacts.where((contact)=> contact.phones.isEmpty).map((contact)=> {
    'name' : contact.displayName,
    'phoneNumber': contact.phones.first.number.replaceAll(RegExp(r'[^\d+]'), ''),
    'photo':contact.photo,
   }).toList();

   final usersSnapshot = await firestore.collection("users").get();

   final registeredUsers = usersSnapshot.docs.map((doc)=>UserModel.fromFirestore(doc)).toList();

   final matchedContacts  = phoneNumber.where((contact){
    final phoneNumber = contact["phoneNumber "];
    return registeredUsers.any((user)=>user.phoneNumber==phoneNumber && user.uid!=currentUserId);
   }).map((contact){
    final registeredUser = registeredUsers.firstWhere((user)=> user.phoneNumber==contact["phoneNumber"]);
    return {
     'id':registeredUsers.uid,
     'name':contact['name'],
     'phoneNumber': contact['phoneNumber'],

    };
   }).toList();
   return matchedContacts;

  } catch (e) {
   print("error getting registered to the user");
   return [];
  }
 }


}