import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// [gambar] mengisi tempatnya tanpa terpotong, di latar hitam.
typedef FotoPenuh = ({Widget gambar, String? caption});

Future<void> bukaFotoPenuh(
  BuildContext context,
  List<FotoPenuh> foto, {
  int mulai = 0,
}) => Navigator.of(context, rootNavigator: true).push(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => _LayarFoto(foto, mulai),
  ),
);

/// Foto selayar penuh: geser untuk pindah, cubit untuk memperbesar.
class _LayarFoto extends StatefulWidget {
  const _LayarFoto(this.foto, this.mulai);

  final List<FotoPenuh> foto;
  final int mulai;

  @override
  State<_LayarFoto> createState() => _LayarFotoState();
}

class _LayarFotoState extends State<_LayarFoto> {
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
    final foto = widget.foto;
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
                  if (foto.length > 1)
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
                    child: SizedBox.expand(child: foto[i].gambar),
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
