import 'package:material_ui/material_ui.dart';

import '../../domain/models/kegiatan.dart';
import '../core/foto_penuh.dart';
import '../core/foto_sekolah.dart';

String labelFoto(Kegiatan k, int i) =>
    k.foto[i].caption ?? 'Foto ${i + 1} dari ${k.foto.length}, ${k.judul}';

Future<void> lihatFoto(BuildContext context, Kegiatan kegiatan, int mulai) =>
    bukaFotoPenuh(context, [
      for (final (i, foto) in kegiatan.foto.indexed)
        (
          gambar: FotoSekolah(
            foto,
            label: labelFoto(kegiatan, i),
            fit: BoxFit.contain,
            latar: Colors.black,
          ),
          caption: foto.caption,
        ),
    ], mulai: mulai);
