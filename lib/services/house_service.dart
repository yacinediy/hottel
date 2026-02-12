import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/house_model.dart';

class HouseService {
  final _db = FirebaseFirestore.instance;

  Future<String> createHouse(HouseModel house) async {
    var ref = await _db.collection("houses").add(house.toMap());
    return ref.id;
  }

  Future<List<HouseModel>> getMyHouses(String ownerId) async {
    var snap = await _db
        .collection("houses")
        .where("ownerId", isEqualTo: ownerId)
        .orderBy("createdAt", descending: true)
        .get();

    return snap.docs.map((e) => HouseModel.fromMap(e.data(), e.id)).toList();
  }

  Future<void> updateHouse(String id, Map<String, dynamic> data) async {
    await _db.collection("houses").doc(id).update(data);
  }

  Future<void> deleteHouse(String id) async {
    await _db.collection("houses").doc(id).delete();
  }
}
