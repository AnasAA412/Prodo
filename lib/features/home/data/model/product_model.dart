// ignore_for_file: public_member_api_docs, sort_constructors_first

import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

class ProductModel {
  String? id;
  String? title;
  String? description;
  String? imageUrl;
  num? price;
  Timestamp? createdAt;
  ProductModel({
    this.id,
    this.title,
    this.description,
    this.imageUrl,
    this.price,
    this.createdAt,
  });

  ProductModel copyWith({
    String? id,
    String? title,
    String? description,
    String? imageUrl,
    num? price,
    Timestamp? createdAt,
  }) {
    return ProductModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      price: price ?? this.price,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'price': price,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] != null ? map['id'] as String : null,
      title: map['title'] != null ? map['title'] as String : null,
      description: map['description'] != null
          ? map['description'] as String
          : null,
      imageUrl: map['imageUrl'] != null ? map['imageUrl'] as String : null,
      price: map['price'] != null ? map['price'] as num : null,
      createdAt: map['createdAt'] as Timestamp,
    );
  }
}
