import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/sos_bloc.dart';
import '../../logic/sos_event.dart';
import '../../logic/sos_state.dart';
import '../../services/shake_detector_service.dart';
import '../../services/sos_service.dart';

class SafetyHomeScreen extends StatelessWidget {
  const SafetyHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final shakeService = ShakeDetectorService(
          threshold: 15.0,
          windowDuration: const Duration(seconds: 2),
          requiredShakes: 3,
        )..startListening();

        return SOSBloc(
          sosService: SOSService(),
          shakeDetectorService: shakeService,
        );
      },
      child: const _SafetyHomeView(),
    );
  }
}

class _SafetyHomeView extends StatelessWidget {
  const _SafetyHomeView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF2F8),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Safety Alert',
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: BlocConsumer<SOSBloc, SOSState>(
        listener: (context, state) {
          if (state is SOSError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: ${state.message}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          return SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 24),
                _StatusBanner(state: state),
                const Spacer(),
                _PulsingSOSButton(state: state),
                const Spacer(),
                // Show contact progress when active
                if (state is SOSActive) _ContactProgressCard(state: state),
                if (state is SOSRecordingOnly) _RecordingCard(state: state),
                if (state is SOSIdle) _IdleInfoCard(),
                const SizedBox(height: 24),
                if (state is! SOSIdle)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          context.read<SOSBloc>().add(const ResetSOS()),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Reset to Idle'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ── Status Banner ──────────────────────────────────────────────────────────────

class _StatusBanner extends StatelessWidget {
  final SOSState state;
  const _StatusBanner({required this.state});

  (String, Color) get _info {
    if (state is SOSIdle) return ('Monitoring Active', Colors.green.shade700);
    if (state is SOSActive) return ('🎙 Recording + 📞 Calling', Colors.red.shade700);
    if (state is SOSRecordingOnly) return ('🎙 Recording Evidence', Colors.orange.shade700);
    return ('Error', Colors.grey);
  }

  @override
  Widget build(BuildContext context) {
    final (label, color) = _info;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Text(label,
              style: TextStyle(
                  color: color, fontWeight: FontWeight.w600, fontSize: 14)),
        ],
      ),
    );
  }
}

// ── Pulsing SOS Button ─────────────────────────────────────────────────────────

class _PulsingSOSButton extends StatefulWidget {
  final SOSState state;
  const _PulsingSOSButton({required this.state});

  @override
  State<_PulsingSOSButton> createState() => _PulsingSOSButtonState();
}

class _PulsingSOSButtonState extends State<_PulsingSOSButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700))
      ..repeat(reverse: true);
    _pulse = Tween<double>(begin: 1.0, end: 1.14).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isActive =>
      widget.state is SOSActive || widget.state is SOSRecordingOnly;

  Color get _color {
    if (widget.state is SOSActive) return Colors.red;
    if (widget.state is SOSRecordingOnly) return Colors.orange;
    return const Color(0xFFE91E8C);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (_, child) {
        final scale = _isActive ? _pulse.value : 1.0;
        return Transform.scale(scale: scale, child: child);
      },
      child: GestureDetector(
        onTap: () {
          if (widget.state is SOSIdle) {
            context.read<SOSBloc>().add(const ShakeDetected());
          }
        },
        child: Container(
          width: 200,
          height: 200,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _color,
            boxShadow: [
              BoxShadow(
                  color: _color.withOpacity(0.45),
                  blurRadius: 45,
                  spreadRadius: 10),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _isActive ? Icons.wifi_calling_3_rounded : Icons.sos_rounded,
                color: Colors.white,
                size: 64,
              ),
              const SizedBox(height: 6),
              Text(
                widget.state is SOSIdle ? 'TAP / SHAKE' : 'SOS ACTIVE',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Contact Progress Card ──────────────────────────────────────────────────────

class _ContactProgressCard extends StatelessWidget {
  final SOSActive state;
  const _ContactProgressCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final contacts = kEmergencyContacts;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.red.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.record_voice_over_rounded,
                  color: Colors.red, size: 20),
              const SizedBox(width: 8),
              const Text('Recording + Calling simultaneously',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Colors.red)),
            ],
          ),
          const SizedBox(height: 14),
          ...List.generate(contacts.length, (i) {
            final isCurrent = i == state.currentCallIndex;
            final isDone = i < state.currentCallIndex;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Icon(
                    isDone
                        ? Icons.check_circle_rounded
                        : isCurrent
                        ? Icons.phone_in_talk_rounded
                        : Icons.phone_outlined,
                    color: isDone
                        ? Colors.green
                        : isCurrent
                        ? Colors.red
                        : Colors.grey.shade400,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    contacts[i],
                    style: TextStyle(
                      fontWeight: isCurrent
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: isCurrent ? Colors.red : Colors.black54,
                      fontSize: 14,
                    ),
                  ),
                  if (isCurrent) ...[
                    const SizedBox(width: 8),
                    const _BlinkingDot(),
                  ],
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ── Recording Only Card ────────────────────────────────────────────────────────

class _RecordingCard extends StatelessWidget {
  final SOSRecordingOnly state;
  const _RecordingCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final fileName = state.filePath.split('/').last;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.orange.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 6)),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.mic_rounded, color: Colors.orange, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('All contacts dialled. Recording evidence.',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 4),
                Text(fileName,
                    style: const TextStyle(
                        color: Colors.black45, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Idle Info Card ─────────────────────────────────────────────────────────────

class _IdleInfoCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.info_outline_rounded,
                  color: Theme.of(context).colorScheme.primary, size: 22),
              const SizedBox(width: 10),
              const Text('How it works',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          const _InfoRow(icon: Icons.vibration_rounded,
              text: 'Shake phone 3× fast  or tap the SOS button'),
          const _InfoRow(icon: Icons.mic_rounded,
              text: 'Microphone starts recording immediately'),
          const _InfoRow(icon: Icons.phone_rounded,
              text: 'All emergency contacts dialled one by one'),
          const _InfoRow(icon: Icons.save_rounded,
              text: 'Audio saved locally as evidence'),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.black38),
          const SizedBox(width: 10),
          Expanded(
              child: Text(text,
                  style: const TextStyle(
                      fontSize: 13, color: Colors.black54))),
        ],
      ),
    );
  }
}

// ── Blinking Dot (shows active call) ──────────────────────────────────────────

class _BlinkingDot extends StatefulWidget {
  const _BlinkingDot();

  @override
  State<_BlinkingDot> createState() => _BlinkingDotState();
}

class _BlinkingDotState extends State<_BlinkingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _c,
      child: Container(
        width: 8,
        height: 8,
        decoration:
        const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
      ),
    );
  }
}
