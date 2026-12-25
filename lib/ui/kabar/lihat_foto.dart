import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/kegiatan.dart';
import '../core/foto_sekolah.dart';

String labelFoto(Kegiatan k, int i) =>
    k.foto[i].caption ?? 'Foto ${i + 1} dari ${k.foto.length}, ${k.judul}';

Future<void> lihatFoto(BuildContext context, Kegiatan kegiatan, int mulai) =>
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => _LihatFoto(kegiatan, mulai),
      ),
    );

/// Foto selayar penuh: geser untuk pindah, cubit untuk memperbesar.
class _LihatFoto extends StatefulWidget {
  const _LihatFoto(this.kegiatan, this.mulai);

  final Kegiatan kegiatan;
  final int mulai;

  @override
  State<_LihatFoto> createState() => _LihatFotoState();
}

class _LihatFotoState extends State<_LihatFoto> {
  late final _halaman = PageController(initialPage: widget.mulai);
  late int _ke = widget.mulai;

  @override
  void dispose() {
    _halaman.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final foto = widget.kegiatan.foto;
    final caption = foto[_ke].caption;
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Column(
            children: [
              Row(
                children: [
                  const CloseButton(color: Colors.white),
                  Expanded(
                    child: Text(
                      '${_ke + 1} dari ${foto.length}',
                      style: huruf.bodyLarge?.copyWith(color: Colors.white),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: PageView.builder(
                  controller: _halaman,
                  itemCount: foto.length,
                  onPageChanged: (i) => setState(() => _ke = i),
                  itemBuilder: (_, i) => InteractiveViewer(
                    maxScale: 4,
                    child: SizedBox.expand(
                      child: FotoSekolah(
                        foto[i],
                        label: labelFoto(widget.kegiatan, i),
                        fit: BoxFit.contain,
                        latar: Colors.black,
                      ),
                    ),
                  ),
                ),
              ),
              if (caption != null)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    caption,
                    style: huruf.bodyLarge?.copyWith(color: Colors.white),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
