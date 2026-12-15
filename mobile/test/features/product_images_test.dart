import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartshop/core/images/product_images.dart';
import 'package:smartshop/core/offline/offline_store.dart';
import 'package:smartshop/features/products/domain/product.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'offline_test.dart' show memoryStore;
import 'products_test.dart' show productJson;

/// Serves canned photo bytes by URL and counts the downloads; anything else is a dead line.
class PhotoServer implements HttpClientAdapter {
  final Map<String, List<int>> photos = {};
  final List<String> requests = [];
  bool online = true;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    final url = options.uri.toString();
    requests.add(url);
    if (!online) throw DioException.connectionError(requestOptions: options, reason: 'offline');
    final bytes = photos[url];
    if (bytes == null) return ResponseBody.fromBytes(const [], 404);
    return ResponseBody.fromBytes(bytes, 200, headers: {'content-type': ['image/jpeg']});
  }

  @override
  void close({bool force = false}) {}
}

const _v1 = 'https://api.test/api/v1/public/catalog-images/5?v=100';
const _v2 = 'https://api.test/api/v1/public/catalog-images/5?v=200';

void main() {
  sqfliteFfiInit();

  late OfflineStore store;
  late PhotoServer server;

  setUp(() {
    store = memoryStore();
    server = PhotoServer()..photos.addAll({_v1: [1, 2, 3], _v2: [4, 5, 6]});
  });
  tearDown(() => store.close());

  test('a product carries its catalog photo through the held-cart shape', () {
    final product = Product.fromJson({...productJson(id: 9), 'image_url': _v1});
    expect(product.imageUrl, _v1);
    expect(Product.fromJson(product.toJson()).imageUrl, _v1);
    expect(Product.fromJson(productJson(id: 9)).imageUrl, isNull);
  });

  test('a photo is downloaded once, then comes from the phone even with no line', () async {
    final images = ProductImages(store, adapter: server);
    expect(await images.load(_v1), [1, 2, 3]);
    expect(server.requests, [_v1]);

    // A fresh start (memory empty) and no internet: the phone still has it.
    server.online = false;
    final again = ProductImages(store, adapter: server);
    expect(await again.load(_v1), [1, 2, 3]);
    expect(server.requests, [_v1], reason: 'never downloaded twice');
  });

  test('a new photo replaces the old one; a missing one stays a placeholder and is tried again', () async {
    final images = ProductImages(store, adapter: server);
    await images.load(_v1);
    expect(await images.load(_v2), [4, 5, 6]);
    expect(await store.image(_v1), isNull, reason: 'the old version leaves the phone');

    server.online = false;
    expect(await images.load('https://api.test/api/v1/public/catalog-images/6?v=1'), isNull);
    server.online = true;
    expect(await images.load('https://api.test/api/v1/public/catalog-images/6?v=1'), isNull, reason: '404: no photo');
    expect(server.requests.where((u) => u.contains('/6?')), hasLength(2));
  });
}
