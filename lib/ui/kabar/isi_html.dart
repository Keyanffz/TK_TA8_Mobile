import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/services/pembuka_tautan.dart';
import '../../utils/html_sederhana.dart';
import '../core/tema/warna.dart';

class IsiHtml extends ConsumerStatefulWidget {
  const IsiHtml(this.html, {super.key});

  final String html;

  @override
  ConsumerState<IsiHtml> createState() => _IsiHtmlState();
}

class _IsiHtmlState extends ConsumerState<IsiHtml> {
  late List<Blok> _blok = bacaHtml(widget.html);
  final _pengenal = <String, TapGestureRecognizer>{};

  @override
  void didUpdateWidget(IsiHtml lama) {
    super.didUpdateWidget(lama);
    if (widget.html != lama.html) _blok = bacaHtml(widget.html);
  }

  @override
  void dispose() {
    for (final p in _pengenal.values) {
      p.dispose();
    }
    super.dispose();
  }

  TapGestureRecognizer? _pengenalUntuk(String? tautan) {
    final uri = tautan == null ? null : PembukaTautan.periksa(tautan);
    if (uri == null) return null;
    return _pengenal.putIfAbsent(
      tautan!,
      () => TapGestureRecognizer()..onTap = () => _buka(uri),
    );
  }

  Future<void> _buka(Uri uri) async {
    final papan = ScaffoldMessenger.of(context);
    if (await ref.read(pembukaTautanProvider).buka(uri)) return;
    papan.showSnackBar(
      SnackBar(content: Text('Tautan tidak dapat dibuka di HP ini: $uri')),
    );
  }

  InlineSpan _potongan(Potongan p) {
    final pengenal = _pengenalUntuk(p.tautan);
    return TextSpan(
      text: p.teks,
      recognizer: pengenal,
      style: TextStyle(
        fontWeight: p.tebal || pengenal != null ? FontWeight.w700 : null,
        fontStyle: p.miring ? FontStyle.italic : null,
        color: pengenal != null ? Warna.hijauTua : null,
        decoration: TextDecoration.combine([
          if (p.garisBawah || pengenal != null) TextDecoration.underline,
          if (p.coret) TextDecoration.lineThrough,
        ]),
      ),
    );
  }

  Widget _bangun(TextTheme huruf, Blok b) {
    if (b.jenis == JenisBlok.garis) {
      return const Divider(color: Warna.garis, height: 1);
    }
    final teks = Text.rich(
      TextSpan(children: [for (final p in b.isi) _potongan(p)]),
      style: switch (b.jenis) {
        JenisBlok.judul => huruf.titleLarge,
        JenisBlok.kutipan => huruf.bodyLarge?.copyWith(color: Warna.teksRedup),
        _ => huruf.bodyLarge,
      },
    );
    if (b.jenis == JenisBlok.kutipan) {
      return Padding(padding: const EdgeInsets.only(left: 16), child: teks);
    }
    if (b.tingkat == 0) return teks;
    return Padding(
      padding: EdgeInsets.only(left: (b.tingkat - 1) * 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 24),
            child: Text(b.penanda ?? '', style: huruf.bodyLarge),
          ),
          Expanded(child: teks),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, b) in _blok.indexed) ...[
          if (i > 0) SizedBox(height: b.penanda == null ? 12 : 6),
          // Satu bagian per blok, supaya pembaca layar tidak melompati paragraf yang berisi tautan.
          Semantics(
            container: true,
            header: b.jenis == JenisBlok.judul,
            child: _bangun(huruf, b),
          ),
        ],
      ],
    );
  }
}
