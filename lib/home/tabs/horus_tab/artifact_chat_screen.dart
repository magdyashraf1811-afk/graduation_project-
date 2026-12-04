import 'dart:async';
import 'dart:io';
import 'package:athaar_app/models/scan_apis/prediction_model.dart';
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';
class ArtifactChatScreen extends StatefulWidget {
  final String imagePath;
  final PredictionModel prediction;
  final AudioPlayer audioPlayer;

  const ArtifactChatScreen({
    super.key,
    required this.imagePath,
    required this.prediction,
    required this.audioPlayer,
  });

  @override
  State<ArtifactChatScreen> createState() => _ArtifactChatScreenState();
}

class _ArtifactChatScreenState extends State<ArtifactChatScreen> {
  static const Color gold = Color(0xFFD4AF37);
  static const Color navy = Color(0xFF0D1B2A);
  static const Color messageColor = Color(0xFF172A3A);

  final TextEditingController _messageController = TextEditingController();
  bool _isAudioLoading = false;

  Future<void> _toggleAudio() async {
    final player = widget.audioPlayer;
    final audioUrl = widget.prediction.audioUrl;

    if (audioUrl.isEmpty) {
      _showMessage('Audio guide is not available.');
      return;
    }

    if (_isAudioLoading) return;

    try {
      if (player.playing) {
        await player.pause();
        return;
      }

      setState(() => _isAudioLoading = true);

      if (player.processingState == ProcessingState.idle) {
        await player.setUrl(audioUrl);
      } else if (player.processingState == ProcessingState.completed) {
        await player.seek(Duration.zero);
      }

      unawaited(player.play());
    } catch (e) {
      _showMessage('Could not play audio guide.');
    } finally {
      if (mounted) {
        setState(() => _isAudioLoading = false);
      }
    }
  }

  void _sendMessage() {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;

    _messageController.clear();
    _showMessage('Horus chat service is not connected yet.');
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    // AudioPlayer belongs to ScanArtifactScreen; do not dispose it here.
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: navy,
      appBar: AppBar(
        backgroundColor: navy,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
          ),
        ),
        title: const Row(
          children: [
            Icon(Icons.auto_awesome, color: gold, size: 22),
            SizedBox(width: 10),
            Text(
              'Horus Assistant',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
                children: [
                  _buildCapturedImage(),
                  const SizedBox(height: 24),
                  _buildHorusMessage(),
                  const SizedBox(height: 24),
                  const Center(
                    child: Text(
                      '✦  END OF ARTIFACT INTRODUCTION  ✦',
                      style: TextStyle(
                        color: Colors.white38,
                        fontSize: 10,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _buildChatInput(),
          ],
        ),
      ),
    );
  }

  Widget _buildCapturedImage() {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.78,
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: messageColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: gold.withValues(alpha: 0.35)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Image.file(
            File(widget.imagePath),
            height: 230,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                height: 180,
                color: Colors.black26,
                alignment: Alignment.center,
                child: const Icon(
                  Icons.broken_image_outlined,
                  color: Colors.white54,
                  size: 40,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHorusMessage() {
    final prediction = widget.prediction;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHorusAvatar(),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 4),
                child: Text(
                  'HORUS',
                  style: TextStyle(
                    color: gold,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: messageColor,
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(20),
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ),
                  border: Border.all(color: gold.withValues(alpha: 0.18)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Greetings, explorer! ✨',
                      style: TextStyle(
                        color: gold,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'I have identified the artifact in your photo. '
                          'Let me tell you its story!',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Divider(color: Colors.white12),
                    const SizedBox(height: 10),
                    Text(
                      prediction.name,
                      style: const TextStyle(
                        color: gold,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      prediction.description.isEmpty
                          ? 'No description available.'
                          : prediction.description,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        height: 1.8,
                      ),
                    ),
                    const SizedBox(height: 18),
                    _buildConfidence(),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _buildAudioButton(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHorusAvatar() {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: gold.withValues(alpha: 0.12),
        border: Border.all(color: gold.withValues(alpha: 0.65), width: 1.3),
      ),
      child: const Icon(
        Icons.remove_red_eye_rounded,
        color: gold,
        size: 23,
      ),
    );
  }

  Widget _buildConfidence() {
    final confidence = widget.prediction.confidence;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: gold.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.verified_rounded, color: gold, size: 19),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Recognition Confidence',
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ),
          Text(
            '${(confidence * 100).toStringAsFixed(2)}%',
            style: const TextStyle(
              color: gold,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioButton() {
    return StreamBuilder<PlayerState>(
      stream: widget.audioPlayer.playerStateStream,
      initialData: widget.audioPlayer.playerState,
      builder: (context, snapshot) {
        final isPlaying = snapshot.data?.playing ?? false;

        return GestureDetector(
          onTap: _isAudioLoading ? null : _toggleAudio,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
            decoration: BoxDecoration(
              color: gold.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: gold.withValues(alpha: 0.35)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_isAudioLoading)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: gold,
                    ),
                  )
                else
                  Icon(
                    isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: gold,
                    size: 21,
                  ),
                const SizedBox(width: 7),
                const Text(
                  'Listen to Horus',
                  style: TextStyle(
                    color: gold,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildChatInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: Color(0xFF111F2D),
        border: Border(top: BorderSide(color: Colors.white10)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _sendMessage(),
              decoration: InputDecoration(
                hintText: 'Ask Horus about this artifact...',
                hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
                filled: true,
                fillColor: messageColor,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 13,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: const BorderSide(color: Colors.white12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: const BorderSide(color: gold),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: _sendMessage,
            child: Container(
              width: 46,
              height: 46,
              decoration: const BoxDecoration(color: gold, shape: BoxShape.circle),
              child: const Icon(Icons.send_rounded, color: navy, size: 21),
            ),
          ),
        ],
      ),
    );
  }
}