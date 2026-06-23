import 'package:flutter/material.dart';

void main() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: CaptureOverlay(),
    ),
  );
}

enum CaptureState { text, voice, camera, gallery, success }

class CaptureOverlay extends StatefulWidget {
  const CaptureOverlay({super.key});

  @override
  State<CaptureOverlay> createState() => _CaptureOverlayState();
}

class _CaptureOverlayState extends State<CaptureOverlay> {
  CaptureState _currentState = CaptureState.text;
  
  // --- NEW: State variables for the dropdown ---
  String _selectedDatabase = 'Inbox';
  final List<String> _availableDatabases = ['Inbox', 'Projects', 'Ideas', 'Tasks','More..'];

  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // --- HELPER COMPONENTS ---

  Widget _buildModeButton(IconData icon, CaptureState targetState) {
    bool isActive = _currentState == targetState;
    return GestureDetector(
      onTap: () {
        setState(() => _currentState = targetState);
      },
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF1A1A1A) : Colors.transparent,
          border: Border.all(
            color: isActive ? const Color(0xFF1A1A1A) : Colors.grey.shade300,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
          child: Icon(
            icon,
            color: isActive ? Colors.white : Colors.black87,
            size: 22,
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.arrow_forward, size: 20),
                const SizedBox(width: 8),
                
                // --- UPDATED: Dynamic Dropdown replacing the static Text ---
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedDatabase,
                    icon: const Icon(Icons.keyboard_arrow_down, size: 22, color: Colors.black87),
                    isDense: true, // Keeps the dropdown vertically compact
                    style: const TextStyle(
                      fontSize: 18, 
                      fontWeight: FontWeight.w700, 
                      color: Colors.black87,
                    ),
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _selectedDatabase = newValue;
                        });
                      }
                    },
                    items: _availableDatabases.map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Thu 18 Jun · 14:32',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
          ],
        ),
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.close, size: 28),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
      ],
    );
  }

  // --- STATE 1: TEXT CAPTURE ---
  Widget _buildTextCapture() {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300, width: 1.5),
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Scrollbar(
          controller: _scrollController,
          thickness: 8,
          radius: const Radius.circular(4),
          child: TextField(
            controller: _textController,
            scrollController: _scrollController,
            maxLines: null,
            minLines: null,
            expands: true,
            style: const TextStyle(fontSize: 28, height: 1.4, color: Colors.black87),
            decoration: const InputDecoration(
              border: InputBorder.none,
              hintText: 'Start typing...',
            ),
          ),
        ),
      ),
    );
  }

  // --- STATE 2: VOICE CAPTURE ---
  Widget _buildVoiceCapture() {
    return Expanded(
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () {},
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    color: Color(0xFF1A1A1A),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.mic_none, color: Colors.white, size: 36),
                ),
              ),
              const SizedBox(height: 30),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _waveBar(16), _waveBar(24), _waveBar(12), _waveBar(32), 
                  _waveBar(24), _waveBar(10), _waveBar(14), _waveBar(20),
                  _waveBar(12), _waveBar(36), _waveBar(24),
                ],
              ),
              
              const SizedBox(height: 30),
              
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  '"Add friction to the onboarding flow — too many users are skipping setup..."',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, height: 1.4),
                ),
              ),
              const SizedBox(height: 20),
              
              Text(
                'Streaming transcription · tap mic to stop',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _waveBar(double height) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 3),
      width: 4,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFF4A4A4A),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  // --- STATE 3 & 4: CAMERA & GALLERY CAPTURE ---
  Widget _buildDarkScreenCapture(String modeName) {
    return Expanded(
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  modeName == 'Camera' ? Icons.camera_alt_outlined : Icons.photo_outlined,
                  color: Colors.white54,
                  size: 48,
                ),
                const SizedBox(height: 16),
                Text(
                  '$modeName Interface',
                  style: const TextStyle(color: Colors.white54, fontSize: 18),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- STATE 5: SUCCESS / SYNCING ---
  Widget _buildSuccessState() {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: const BoxDecoration(
                color: Color(0xFF1A1A1A),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 32),
            ),
            const SizedBox(height: 24),
            const Text(
              'Saved to Inbox',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F3E8), 
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.circle, color: Color(0xFF4CAF50), size: 10),
                  SizedBox(width: 6),
                  Text(
                    'Syncing to Notion...',
                    style: TextStyle(color: Color(0xFF2E7D32), fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            Text(
              'Thu 18 Jun · 14:32\nCaptured Item',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey.shade600, height: 1.5),
            ),
            const SizedBox(height: 24),
            
            TextButton.icon(
              onPressed: () {
                setState(() => _currentState = CaptureState.text);
              },
              icon: const Icon(Icons.undo, size: 18),
              label: const Text('Undo', style: TextStyle(fontSize: 16)),
            ),
            
            const SizedBox(height: 40),
            Text(
              'App closes in 2s',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: _currentState == CaptureState.success
                ? _buildSuccessState() 
                : Column(
                    key: const ValueKey('capture_layout'),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 20),
                      
                      if (_currentState == CaptureState.text) _buildTextCapture(),
                      if (_currentState == CaptureState.voice) _buildVoiceCapture(),
                      if (_currentState == CaptureState.camera) _buildDarkScreenCapture('Camera'),
                      if (_currentState == CaptureState.gallery) _buildDarkScreenCapture('Gallery'),
                      
                      const SizedBox(height: 20),
                      
                      Row(
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  _buildModeButton(Icons.edit, CaptureState.text),
                                  const SizedBox(width: 8),
                                  _buildModeButton(Icons.mic_none, CaptureState.voice),
                                  const SizedBox(width: 8),
                                  _buildModeButton(Icons.photo_outlined, CaptureState.gallery),
                                  const SizedBox(width: 8),
                                  _buildModeButton(Icons.camera_alt_outlined, CaptureState.camera),
                                ],
                              ),
                            ),
                          ),
                          
                          const SizedBox(width: 8),
                          
                          if (_currentState != CaptureState.success)
                            SizedBox(
                              height: 46, 
                              child: OutlinedButton.icon(
                                onPressed: () => setState(() => _currentState = CaptureState.success),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  side: BorderSide(color: Colors.grey.shade300, width: 1.5),
                                ),
                                icon: const Icon(Icons.arrow_upward, color: Colors.black, size: 18),
                                label: const Text(
                                  'Save',
                                  style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}