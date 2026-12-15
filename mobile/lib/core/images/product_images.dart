import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../offline/offline_store.dart';
import '../providers.dart';
import '../theme/hisbah_tokens.dart';

/// Catalog photos (set by the platform admin): downloaded once, kept in the phone's database so
/// they show offline and never cost the line twice. The URL carries the photo's version, so a new
/// photo is a new address and the old one is dropped.
class ProductImages {
  ProductImages(this._store, {HttpClientAdapter? adapter})
    : _dio = Dio(
        BaseOptions(
          responseType: ResponseType.bytes,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 30),
        ),
      ) {
    if (adapter != null) _dio.httpClientAdapter = adapter;
  }

  final OfflineStore? _store;
  final Dio _dio;

  /// Recently shown photos, newest last.
  final _memory = <String, Uint8List>{}; // a map literal keeps insertion order
  final _pending = <String, Future<Uint8List?>>{};
  static const _memoryLimit = 150;

  Uint8List? cached(String url) => _memory[url];

  /// The photo at [url]: from memory, the phone, or the server; null when it cannot be had now.
  Future<Uint8List?> load(String url) => _pending[url] ??= _load(url).whenComplete(() {
    _pending.remove(url); // a block: returning the removed future would make it wait on itself
  });

  Future<Uint8List?> _load(String url) async {
    final store = _store;
    final usable = store != null && await store.available;
    var bytes = usable ? await store.image(url) : null;
    if (bytes == null) {
      try {
        final response = await _dio.get<List<int>>(url);
        final data = response.data;
        if (data == null || data.isEmpty) return null;
        bytes = Uint8List.fromList(data);
        if (usable) await store.putImage(url, bytes);
      } on DioException {
        return null; // no line or no photo: the placeholder stays, the next view tries again
      }
    }
    _memory.remove(url);
    _memory[url] = bytes;
    if (_memory.length > _memoryLimit) _memory.remove(_memory.keys.first);
    return bytes;
  }
}

final productImagesProvider = Provider<ProductImages>(
  (ref) => ProductImages(ref.watch(offlineStoreProvider), adapter: ref.watch(httpAdapterProvider)),
);

/// A product's catalog photo in a [size] square, or a quiet mark while it loads or when there is
/// none ([placeholder] false hides the space instead, for rows where most products have no photo).
class ProductPhoto extends ConsumerStatefulWidget {
  const ProductPhoto({super.key, required this.url, this.size = 40, this.placeholder = true});

  final String? url;
  final double size;
  final bool placeholder;

  @override
  ConsumerState<ProductPhoto> createState() => _ProductPhotoState();
}

class _ProductPhotoState extends ConsumerState<ProductPhoto> {
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  @override
  void didUpdateWidget(ProductPhoto old) {
    super.didUpdateWidget(old);
    if (old.url != widget.url) _fetch();
  }

  void _fetch() {
    final url = widget.url;
    if (url == null) {
      _bytes = null;
      return;
    }
    final images = ref.read(productImagesProvider);
    _bytes = images.cached(url);
    if (_bytes != null) return;
    images.load(url).then((bytes) {
      if (mounted && widget.url == url && bytes != null) setState(() => _bytes = bytes);
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final bytes = _bytes;
    if (widget.url == null && !widget.placeholder) return const SizedBox.shrink();
    final pixels = (size * MediaQuery.devicePixelRatioOf(context)).round();
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: HisbahColors.raised,
        borderRadius: BorderRadius.circular(size / 5),
        border: Border.all(color: HisbahColors.border),
      ),
      child: bytes == null
          ? Icon(Icons.inventory_2_outlined, size: size * 0.45, color: HisbahColors.inkMuted)
          : Image.memory(
              bytes,
              fit: BoxFit.contain,
              cacheWidth: pixels,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => Icon(Icons.inventory_2_outlined, size: size * 0.45, color: HisbahColors.inkMuted),
            ),
    );
  }
}
