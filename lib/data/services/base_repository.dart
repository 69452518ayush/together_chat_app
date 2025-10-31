import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

abstract class BaseRepository{
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firebase = FirebaseFirestore.instance;

  User ? get  currentUSer => auth.currentUser;
  String  get uid => currentUSer?.uid ?? "";
  bool get isAuthenticated => currentUSer != null;

}

