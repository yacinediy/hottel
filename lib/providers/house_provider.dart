import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/house_model.dart';
import '../services/house_service.dart';

class HouseProvider with ChangeNotifier {
  final HouseService _service = HouseService();
  final _db = FirebaseFirestore.instance;

  // -------------------------
  // CREATE EMPTY HOUSE TO GET ID
  // -------------------------
  Future<DocumentReference> createEmptyHouse() async {
    return await _db.collection("houses").add({});
  }

  // -------------------------
  // UPDATE HOUSE WITH FULL DATA
  // -------------------------
  Future<void> updateHouse(HouseModel house) async {
    return await _db.collection("houses").doc(house.id).set(house.toMap());
  }

  List<HouseModel> myHouses = [];

  Future<void> loadMyHouses(String ownerId) async {
    myHouses = await _service.getMyHouses(ownerId);
    notifyListeners();
  }

  Future<String> createHouse(HouseModel house) async {
    final id = await _service.createHouse(house);
    await loadMyHouses(house.ownerId);
    return id;
  }

  // Future<void> updateHouse(String id, Map<String, dynamic> data) async {
  //   await _service.updateHouse(id, data);
  //   notifyListeners();
  // }

  Future<void> deleteHouse(String id, String ownerId) async {
    await _service.deleteHouse(id);
    await loadMyHouses(ownerId);
  }
}
