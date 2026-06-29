// ============================================================
// Simulation History Page
// ------------------------------------------------------------
// This page displays all saved elevator simulation activities
// and operational records from the local SQLite database.
//
// Features:
// - Displays elevator simulation history
// - Tracks emergency events
// - Shows visited floors statistics
// - Displays system activity timeline
// - Supports pull-to-refresh functionality
//
// Technologies Used:
// - Flutter
// - SQLite Database
// - Local Data Monitoring
// ============================================================

import 'package:flutter/material.dart';

import '../../../../core/database/app_database.dart';

// Main history page for displaying simulation records.
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {

  // Stores all simulation history records.
  List<Map<String, dynamic>> _history = [];

  // Controls loading state while fetching database data.
  bool _isLoading = true;

  // Application theme colors.
  static const Color _bg = Color(0xFF071820);
  static const Color _card = Color(0xFF0F2230);
  static const Color _primary = Color(0xFF12E0B0);
  static const Color _textSoft = Color(0xFF9EB6C2);

  @override

  // Load simulation history when page starts.
  void initState() {
    super.initState();
    _loadHistory();
  }

  // Fetch simulation history records from SQLite database.
  Future<void> _loadHistory() async {

    // Open database connection.
    final db = await AppDatabase.instance.database;

    // Query all simulation records ordered by newest first.
    final result = await db.query(
      'simulation_history',
      orderBy: 'id DESC',
    );

    if (!mounted) return;

    // Update page state with fetched records.
    setState(() {
      _history = result;
      _isLoading = false;
    });
  }

  // Calculate total number of simulation runs.
  int get _totalRuns => _history.length;

  // Calculate total emergency events.
  int get _emergencyCount {
    return _history
        .where(
          (item) => item['status']
          .toString()
          .toLowerCase()
          .contains('emergency'),
    )
        .length;
  }

  // Calculate unique visited floors.
  int get _visitedFloors {
    final floors =
    _history.map((item) => item['floor']).toSet();

    return floors.length;
  }

  @override

  // Builds the history page user interface.
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,

      // Top application bar.
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        title: const Text(
          'Simulation History',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
          ),
        ),
        iconTheme:
        const IconThemeData(color: Colors.white),
      ),

      // Display loading indicator while fetching data.
      body: _isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: _primary,
        ),
      )

      // Refreshable history list.
          : RefreshIndicator(
        onRefresh: _loadHistory,
        color: _primary,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [

            // Top statistics summary card.
            _HeaderCard(
              totalRuns: _totalRuns,
              emergencyCount: _emergencyCount,
              visitedFloors: _visitedFloors,
            ),

            const SizedBox(height: 22),

            // Section title.
            const Text(
              'Recent Activity',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),

            const SizedBox(height: 14),

            // Empty state or history records.
            if (_history.isEmpty)
              const _EmptyHistory()
            else
              ..._history.map(
                    (item) =>
                    _HistoryTile(item: item),
              ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// Header Statistics Card
// Displays overall simulation statistics.
// ============================================================

class _HeaderCard extends StatelessWidget {
  final int totalRuns;
  final int emergencyCount;
  final int visitedFloors;

  const _HeaderCard({
    required this.totalRuns,
    required this.emergencyCount,
    required this.visitedFloors,
  });

  static const Color _card = Color(0xFF0F2230);
  static const Color _primary = Color(0xFF12E0B0);
  static const Color _textSoft = Color(0xFF9EB6C2);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),

      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF0B3A3C),
            Color(0xFF0F2230),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),

        borderRadius: BorderRadius.circular(28),

        border: Border.all(
          color: Colors.white.withOpacity(0.08),
        ),

        boxShadow: [
          BoxShadow(
            color: _primary.withOpacity(0.14),
            blurRadius: 30,
            offset: const Offset(0, 18),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [

          // History icon.
          const Icon(
            Icons.history_rounded,
            color: _primary,
            size: 34,
          ),

          const SizedBox(height: 16),

          // Card title.
          const Text(
            'System Monitoring Log',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 8),

          // Card description.
          const Text(
            'Tracks elevator movements, floor visits, system status, and emergency records.',
            style: TextStyle(
              color: _textSoft,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 22),

          // Statistics overview row.
          Row(
            children: [
              Expanded(
                child: _StatBox(
                  title: 'Runs',
                  value: totalRuns.toString(),
                  icon:
                  Icons.play_arrow_rounded,
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: _StatBox(
                  title: 'Emergency',
                  value:
                  emergencyCount.toString(),
                  icon: Icons.warning_rounded,
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: _StatBox(
                  title: 'Floors',
                  value:
                  visitedFloors.toString(),
                  icon: Icons.layers_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================
// Statistics Box Widget
// Displays individual monitoring statistics.
// ============================================================

class _StatBox extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _StatBox({
    required this.title,
    required this.value,
    required this.icon,
  });

  static const Color _primary = Color(0xFF12E0B0);
  static const Color _textSoft = Color(0xFF9EB6C2);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.16),

        borderRadius:
        BorderRadius.circular(18),

        border: Border.all(
          color: Colors.white.withOpacity(0.08),
        ),
      ),

      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [

          // Statistic icon.
          Icon(
            icon,
            color: _primary,
            size: 20,
          ),

          const SizedBox(height: 10),

          // Statistic value.
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 2),

          // Statistic title.
          Text(
            title,
            style: const TextStyle(
              color: _textSoft,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// History Tile Widget
// Displays a single simulation history record.
// ============================================================

class _HistoryTile extends StatelessWidget {
  final Map<String, dynamic> item;

  const _HistoryTile({required this.item});

  static const Color _card = Color(0xFF0F2230);
  static const Color _primary = Color(0xFF12E0B0);
  static const Color _textSoft = Color(0xFF9EB6C2);

  @override
  Widget build(BuildContext context) {

    // Extract current simulation status.
    final status =
        item['status']?.toString() ?? 'Unknown';

    // Detect emergency records.
    final isEmergency =
    status.toLowerCase().contains('emergency');

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: _card,
        borderRadius:
        BorderRadius.circular(22),
        border: Border.all(
          color: Colors.white.withOpacity(0.08),
        ),
      ),

      child: Row(
        children: [

          // Status icon section.
          Container(
            height: 46,
            width: 46,

            decoration: BoxDecoration(
              color: isEmergency
                  ? Colors.redAccent
                  .withOpacity(0.16)
                  : _primary.withOpacity(0.14),

              borderRadius:
              BorderRadius.circular(16),
            ),

            child: Icon(
              isEmergency
                  ? Icons
                  .warning_amber_rounded
                  : Icons.elevator_rounded,

              color: isEmergency
                  ? Colors.redAccent
                  : _primary,
            ),
          ),

          const SizedBox(width: 14),

          // Simulation information section.
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [

                // Floor and direction details.
                Text(
                  'Floor ${item['floor'] ?? '-'} • ${item['direction'] ?? 'N/A'}',

                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight:
                    FontWeight.w900,
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 5),

                // Current status text.
                Text(
                  status,
                  style: TextStyle(
                    color: isEmergency
                        ? Colors.redAccent
                        : _textSoft,

                    fontWeight: isEmergency
                        ? FontWeight.w800
                        : FontWeight.normal,
                  ),
                ),

                const SizedBox(height: 5),

                // Record timestamp.
                Text(
                  item['created_at']
                      ?.toString() ??
                      '',
                  style: const TextStyle(
                    color: _textSoft,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          // Navigation icon.
          const Icon(
            Icons.chevron_right_rounded,
            color: _textSoft,
          ),
        ],
      ),
    );
  }
}

// ============================================================
// Empty History Widget (so when theres nothing this si what will appaer to user )
// Displayed when there are no simulation records.
// ============================================================

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  static const Color _card = Color(0xFF0F2230);
  static const Color _primary = Color(0xFF12E0B0);
  static const Color _textSoft = Color(0xFF9EB6C2);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(26),

      decoration: BoxDecoration(
        color: _card,
        borderRadius:
        BorderRadius.circular(24),

        border: Border.all(
          color: Colors.white.withOpacity(0.08),
        ),
      ),

      child: const Column(
        children: [

          // Empty state icon.
          Icon(
            Icons.inbox_rounded,
            color: _primary,
            size: 46,
          ),

          SizedBox(height: 14),

          // Empty state title.
          Text(
            'No History Yet',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),

          SizedBox(height: 8),

          // Empty state description.
          Text(
            'Run a simulation first. Your elevator activity will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _textSoft,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}