
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:just_audio/just_audio.dart';

void main() => runApp(const TarjimApp());

class TarjimApp extends StatelessWidget {
  const TarjimApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ترجم أغنيتي',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF111827),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final player = AudioPlayer();
  String songName = 'لم تختر أغنية بعد';
  String message = 'اختر أغنية من هاتفك';
  bool playing = false;

  Future<void> chooseSong() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.audio,
    );

    if (result == null || result.files.single.path == null) return;

    try {
      await player.setFilePath(result.files.single.path!);
      setState(() {
        songName = result.files.single.name;
        message = 'تم تحميل الأغنية بنجاح';
      });
    } catch (e) {
      setState(() => message = 'تعذر تشغيل الملف');
    }
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🎵 ترجم أغنيتي'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            const SizedBox(height: 35),
            const Icon(
              Icons.headphones,
              size: 90,
              color: Colors.deepPurpleAccent,
            ),
            const SizedBox(height: 20),
            const Text(
              'ترجم أغانيك إلى العربية',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 30),
            Card(
              color: const Color(0xFF263449),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      songName,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 15),
                    FilledButton.icon(
                      onPressed: chooseSong,
                      icon: const Icon(Icons.upload_file),
                      label: const Text('اختيار أغنية من الهاتف'),
                    ),
                    const SizedBox(height: 15),
                    Text(message),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              'الكلمات والترجمة',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Your lyrics will appear here',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.deepPurpleAccent,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'ستظهر ترجمة الأغنية هنا',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 19),
            ),
            const Spacer(),
            StreamBuilder<PlayerState>(
              stream: player.playerStateStream,
              builder: (context, snapshot) {
                final isPlaying =
                    snapshot.data?.playing ?? false;

                return IconButton.filled(
                  iconSize: 48,
                  onPressed: songName == 'لم تختر أغنية بعد'
                      ? null
                      : () {
                          if (isPlaying) {
                            player.pause();
                          } else {
                            player.play();
                          }
                        },
                  icon: Icon(
                    isPlaying ? Icons.pause : Icons.play_arrow,
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
