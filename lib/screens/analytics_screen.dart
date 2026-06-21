import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../core/constants.dart';
import '../core/app_colors.dart';
import '../core/app_dimensions.dart';
import '../core/app_text_styles.dart';

// ─────────────────────── Data Model ──────────────────────────────────────────
class _Analytics {
  final int totalStudents;
  final int totalFaculty;
  final int totalTA;
  final int totalCourses;
  final int totalDepartments;
  final Map<int, int> levelCounts;
  final Map<String, int> majorCounts;
  final Map<String, int> entryYearCounts;

  const _Analytics({
    required this.totalStudents,
    required this.totalFaculty,
    required this.totalTA,
    required this.totalCourses,
    required this.totalDepartments,
    required this.levelCounts,
    required this.majorCounts,
    required this.entryYearCounts,
  });
}

// ─────────────────────── Screen ──────────────────────────────────────────────
class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen>
    with TickerProviderStateMixin {
  // ── state ──
  bool _isLoading = true;
  String? _error;
  _Analytics? _data;
  DateTime? _lastUpdated;
  int _touchedPieIndex = -1;

  // ── controllers ──
  late final TabController _tabController;
  late final AnimationController _fadeCtrl;
  late final Animation<double> _fade;

  // ── tab labels ──
  static const _tabs = ['Overview', 'Students', 'Staff', 'Courses'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _fadeCtrl = AnimationController(
        duration: const Duration(milliseconds: 700), vsync: this);
    _fade = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  // ─────────────────────── Data Loading ────────────────────────────────────
  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    _fadeCtrl.reset();
    try {
      final levelRaw = await supabase
          .from('student')
          .select('academiclevel')
          .not('academiclevel', 'is', null);

      final majorRaw = await supabase
          .from('student')
          .select('major')
          .not('major', 'is', null);

      final yearRaw = await supabase
          .from('student')
          .select('entryyear')
          .not('entryyear', 'is', null);

      final sTotal =
          await supabase.from('student').select('studentid').count();
      final fTotal =
          await supabase.from('faculty').select('facultysnn').count();
      final tTotal = await supabase.from('ta').select('tasnn').count();
      final cTotal =
          await supabase.from('course').select('coursecode').count();
      final dTotal =
          await supabase.from('department').select('depcode').count();

      // aggregate level
      final lvl = <int, int>{1: 0, 2: 0, 3: 0, 4: 0};
      for (final s in levelRaw) {
        final l = (s['academiclevel'] as int?) ?? 0;
        if (l >= 1 && l <= 4) lvl[l] = (lvl[l] ?? 0) + 1;
      }

      // aggregate major
      final maj = <String, int>{};
      for (final s in majorRaw) {
        final m = (s['major'] as String?) ?? 'Other';
        maj[m] = (maj[m] ?? 0) + 1;
      }

      // aggregate entry year
      final yr = <String, int>{};
      for (final s in yearRaw) {
        final y = '${s['entryyear'] ?? '?'}';
        yr[y] = (yr[y] ?? 0) + 1;
      }

      setState(() {
        _data = _Analytics(
          totalStudents: sTotal.count,
          totalFaculty: fTotal.count,
          totalTA: tTotal.count,
          totalCourses: cTotal.count,
          totalDepartments: dTotal.count,
          levelCounts: lvl,
          majorCounts: maj,
          entryYearCounts: yr,
        );
        _isLoading = false;
        _lastUpdated = DateTime.now();
      });
      _fadeCtrl.forward();
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = e.toString();
      });
    }
  }

  // ─────────────────────── Build ───────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        tabBarTheme: TabBarThemeData(
          labelColor: const Color(0xFF4F7CFF),
          unselectedLabelColor: AppColors.textLight,
          indicatorColor: const Color(0xFF4F7CFF),
          labelStyle:
              GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13),
          unselectedLabelStyle:
              GoogleFonts.inter(fontWeight: FontWeight.w500, fontSize: 13),
        ),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        body: NestedScrollView(
          headerSliverBuilder: (ctx, _) => [
            _buildAppBar(),
            _buildTabBar(),
          ],
          body: _isLoading
              ? _buildLoader()
              : _error != null
                  ? _buildError()
                  : FadeTransition(
                      opacity: _fade,
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _OverviewTab(data: _data!),
                          _StudentsTab(
                            data: _data!,
                            touchedPieIndex: _touchedPieIndex,
                            onPieTouch: (i) =>
                                setState(() => _touchedPieIndex = i),
                          ),
                          _StaffTab(data: _data!),
                          _CoursesTab(data: _data!),
                        ],
                      ),
                    ),
        ),
      ),
    );
  }

  // ── App bar ──
  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 140,
      floating: false,
      pinned: true,
      backgroundColor: const Color(0xFF4F7CFF),
      elevation: 0,
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
        ),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.refresh_rounded,
                  color: Colors.white, size: 20),
            ),
            onPressed: _load,
            tooltip: 'Refresh Data',
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: _AppBarBackground(lastUpdated: _lastUpdated),
      ),
    );
  }

  // ── Tab bar ──
  Widget _buildTabBar() {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _TabBarDelegate(
        TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: _tabs.map((t) => Tab(text: t)).toList(),
          indicator: UnderlineTabIndicator(
            borderSide: const BorderSide(color: Color(0xFF4F7CFF), width: 3),
            borderRadius: BorderRadius.circular(3),
          ),
          indicatorSize: TabBarIndicatorSize.label,
        ),
      ),
    );
  }

  Widget _buildLoader() => const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4F7CFF)),
        ),
      );

  Widget _buildError() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off_rounded,
                color: AppColors.accentRed, size: 56),
            const SizedBox(height: 16),
            Text('Failed to load analytics',
                style: GoogleFonts.inter(
                    color: AppColors.textDark,
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(_error ?? '',
                style: GoogleFonts.inter(
                    color: AppColors.textLight, fontSize: 12),
                textAlign: TextAlign.center),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4F7CFF),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 12),
              ),
              onPressed: _load,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text('Retry', style: GoogleFonts.inter()),
            ),
          ],
        ),
      );
}

// ─────────────────────── App Bar Background ──────────────────────────────────
class _AppBarBackground extends StatelessWidget {
  final DateTime? lastUpdated;
  const _AppBarBackground({this.lastUpdated});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF4F7CFF),
            Color(0xFF6B93FF),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -30,
            child: Icon(
              Icons.analytics_rounded,
              size: 180,
              color: Colors.white.withValues(alpha: 0.08),
            ),
          ),
          Positioned(
            left: -20,
            bottom: -20,
            child: Icon(
              Icons.show_chart_rounded,
              size: 120,
              color: Colors.white.withValues(alpha: 0.06),
            ),
          ),
          // content
          Positioned(
            left: 20,
            bottom: 16,
            right: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const SizedBox(width: 44), // To align with back button space
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Analytics & Statistics',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -0.5)),
                        if (lastUpdated != null)
                          Text(
                            'Updated ${DateFormat('dd MMM, HH:mm').format(lastUpdated!)}',
                            style: GoogleFonts.inter(
                                color: Colors.white70, fontSize: 12),
                          ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────── Tab Bar Delegate ────────────────────────────────────
class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  const _TabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height + 1;
  @override
  double get maxExtent => tabBar.preferredSize.height + 1;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          tabBar,
          Container(height: 1, color: AppColors.border),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _TabBarDelegate old) => old.tabBar != tabBar;
}

// ═══════════════════════════════════════════════════════════════════════════
//  TAB 1 — Overview
// ═══════════════════════════════════════════════════════════════════════════
class _OverviewTab extends StatelessWidget {
  final _Analytics data;
  const _OverviewTab({required this.data});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,###');
    final kpis = [
      _KpiData('Total Students', fmt.format(data.totalStudents),
          Icons.school_rounded, const Color(0xFF4F7CFF)),
      _KpiData('Faculty Members', fmt.format(data.totalFaculty),
          Icons.person_rounded, const Color(0xFF6B93FF)),
      _KpiData('Teacher Assistants', fmt.format(data.totalTA),
          Icons.people_rounded, const Color(0xFF8BA9FF)),
      _KpiData('Total Courses', fmt.format(data.totalCourses),
          Icons.menu_book_rounded, const Color(0xFFA5BFFF)),
      _KpiData('Departments', fmt.format(data.totalDepartments),
          Icons.business_rounded, const Color(0xFF4F7CFF)),
    ];

    return ListView(
      padding: const EdgeInsets.all(AppDimensions.paddingLG),
      children: [
        _SectionHeader(
            icon: Icons.dashboard_rounded, title: 'Overview Data'),
        const SizedBox(height: AppDimensions.spaceMD),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.2,
          ),
          itemCount: kpis.length,
          itemBuilder: (ctx, i) => _KpiCard(kpi: kpis[i], index: i),
        ),
        const SizedBox(height: AppDimensions.spaceLG),
        _SectionHeader(
            icon: Icons.pie_chart_rounded, title: 'Students by Major'),
        const SizedBox(height: AppDimensions.spaceMD),
        _DonutCard(majorCounts: data.majorCounts, total: data.totalStudents),
        const SizedBox(height: AppDimensions.spaceLG),
        _SectionHeader(
            icon: Icons.bar_chart_rounded, title: 'Students by Level'),
        const SizedBox(height: AppDimensions.spaceMD),
        _LevelBarCard(levelCounts: data.levelCounts),
        const SizedBox(height: 24),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
//  TAB 2 — Students
// ═══════════════════════════════════════════════════════════════════════════
class _StudentsTab extends StatelessWidget {
  final _Analytics data;
  final int touchedPieIndex;
  final ValueChanged<int> onPieTouch;
  const _StudentsTab(
      {required this.data,
      required this.touchedPieIndex,
      required this.onPieTouch});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppDimensions.paddingLG),
      children: [
        _SectionHeader(
            icon: Icons.bar_chart_rounded, title: 'Academic Level Breakdown'),
        const SizedBox(height: AppDimensions.spaceMD),
        _LevelBarCard(levelCounts: data.levelCounts),
        const SizedBox(height: AppDimensions.spaceLG),
        _SectionHeader(
            icon: Icons.donut_large_rounded, title: 'Major Distribution'),
        const SizedBox(height: AppDimensions.spaceMD),
        _DonutCard(majorCounts: data.majorCounts, total: data.totalStudents),
        const SizedBox(height: AppDimensions.spaceLG),
        if (data.entryYearCounts.isNotEmpty) ...[
          _SectionHeader(
              icon: Icons.show_chart_rounded, title: 'Enrollment Trend'),
          const SizedBox(height: AppDimensions.spaceMD),
          _LineChartCard(entryYearCounts: data.entryYearCounts),
          const SizedBox(height: 24),
        ],
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
//  TAB 3 — Staff
// ═══════════════════════════════════════════════════════════════════════════
class _StaffTab extends StatelessWidget {
  final _Analytics data;
  const _StaffTab({required this.data});

  @override
  Widget build(BuildContext context) {
    final total = data.totalFaculty + data.totalTA;
    final facPct = total == 0 ? 0.0 : (data.totalFaculty / total * 100);
    final taPct = total == 0 ? 0.0 : (data.totalTA / total * 100);

    return ListView(
      padding: const EdgeInsets.all(AppDimensions.paddingLG),
      children: [
        _SectionHeader(icon: Icons.people_rounded, title: 'Staff Overview'),
        const SizedBox(height: AppDimensions.spaceMD),
        Row(children: [
          Expanded(
            child: _KpiCard(
              kpi: _KpiData('Faculty', '${data.totalFaculty}',
                  Icons.person_rounded, const Color(0xFF6B93FF)),
              index: 0,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _KpiCard(
              kpi: _KpiData('TAs', '${data.totalTA}', Icons.people_rounded,
                  const Color(0xFF8BA9FF)),
              index: 1,
            ),
          ),
        ]),
        const SizedBox(height: AppDimensions.spaceLG),
        _SectionHeader(
            icon: Icons.pie_chart_outline_rounded, title: 'Staff Ratio'),
        const SizedBox(height: AppDimensions.spaceMD),
        _StaffRatioCard(
            facPct: facPct,
            taPct: taPct,
            totalFaculty: data.totalFaculty,
            totalTA: data.totalTA),
        const SizedBox(height: AppDimensions.spaceLG),
        _SectionHeader(
            icon: Icons.bar_chart_rounded, title: 'Faculty vs TA Comparison'),
        const SizedBox(height: AppDimensions.spaceMD),
        _StaffBarCard(totalFaculty: data.totalFaculty, totalTA: data.totalTA),
        const SizedBox(height: 24),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
//  TAB 4 — Courses
// ═══════════════════════════════════════════════════════════════════════════
class _CoursesTab extends StatelessWidget {
  final _Analytics data;
  const _CoursesTab({required this.data});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppDimensions.paddingLG),
      children: [
        _SectionHeader(icon: Icons.menu_book_rounded, title: 'Courses Overview'),
        const SizedBox(height: AppDimensions.spaceMD),
        Row(children: [
          Expanded(
            child: _KpiCard(
              kpi: _KpiData('Courses', '${data.totalCourses}',
                  Icons.menu_book_rounded, const Color(0xFFF59E0B)),
              index: 0,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _KpiCard(
              kpi: _KpiData('Departments', '${data.totalDepartments}',
                  Icons.business_rounded, const Color(0xFF10B981)),
              index: 1,
            ),
          ),
        ]),
        const SizedBox(height: AppDimensions.spaceLG),
        _SectionHeader(
            icon: Icons.analytics_rounded,
            title: 'Courses per Department (est.)'),
        const SizedBox(height: AppDimensions.spaceMD),
        _CoursesPerDepCard(
            totalCourses: data.totalCourses,
            totalDepartments: data.totalDepartments),
        const SizedBox(height: 24),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
//  Shared Chart & UI Components
// ═══════════════════════════════════════════════════════════════════════════

// ── Section Header ──
class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  const _SectionHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF4F7CFF), Color(0xFF6B93FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                  color: const Color(0xFF4F7CFF).withValues(alpha: 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4))
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
        const SizedBox(width: 14),
        Text(title,
            style: AppTextStyles.titleLarge.copyWith(
                color: AppColors.textDark,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5)),
      ],
    );
  }
}

// ── KPI Data Model ──
class _KpiData {
  final String label;
  final String value;
  final IconData icon;
  final Color baseColor;
  const _KpiData(this.label, this.value, this.icon, this.baseColor);
}

// ── KPI Card ──
class _KpiCard extends StatelessWidget {
  final _KpiData kpi;
  final int index;
  const _KpiCard({required this.kpi, required this.index});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 400 + index * 100),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutBack,
      builder: (_, v, child) => Transform.scale(scale: v.clamp(0.0, 1.0), child: child),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              kpi.baseColor.withValues(alpha: 0.03),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kpi.baseColor.withValues(alpha: 0.15), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: kpi.baseColor.withValues(alpha: 0.12),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [kpi.baseColor, kpi.baseColor.withValues(alpha: 0.7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                      color: kpi.baseColor.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3))
                ],
              ),
              child: Icon(kpi.icon, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(kpi.value,
                      style: GoogleFonts.inter(
                          color: kpi.baseColor,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.5)),
                  const SizedBox(height: 2),
                  Text(kpi.label,
                      style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 11,
                          fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Donut Chart Card ──
class _DonutCard extends StatefulWidget {
  final Map<String, int> majorCounts;
  final int total;
  const _DonutCard({required this.majorCounts, required this.total});

  @override
  State<_DonutCard> createState() => _DonutCardState();
}

class _DonutCardState extends State<_DonutCard> {
  int _touched = -1;

  Color _getMajorColor(String major) {
    switch (major.toUpperCase()) {
      case 'CS':
        return const Color(0xFF4F7CFF);
      case 'IS':
        return const Color(0xFF6B93FF);
      case 'AI':
        return const Color(0xFF8BA9FF);
      case 'ALL':
        return const Color(0xFFA5BFFF);
      default:
        return const Color(0xFF4F7CFF);
    }
  }

  String _fullName(String k) {
    switch (k.toUpperCase()) {
      case 'CS':
        return 'Computer Science';
      case 'IS':
        return 'Information Systems';
      case 'AI':
        return 'Artificial Intelligence';
      case 'ALL':
        return 'General';
      default:
        return k;
    }
  }

  @override
  Widget build(BuildContext context) {
    final entries = widget.majorCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (entries.isEmpty) return _EmptyChart();

    return _ChartCard(
      child: Row(
        children: [
          SizedBox(
            width: 160,
            height: 160,
            child: PieChart(
              PieChartData(
                pieTouchData: PieTouchData(
                  touchCallback: (ev, resp) {
                    setState(() {
                      if (!ev.isInterestedForInteractions ||
                          resp == null ||
                          resp.touchedSection == null) {
                        _touched = -1;
                        return;
                      }
                      _touched = resp.touchedSection!.touchedSectionIndex;
                    });
                  },
                ),
                borderData: FlBorderData(show: false),
                sectionsSpace: 3,
                centerSpaceRadius: 44,
                sections: List.generate(entries.length, (i) {
                  final e = entries[i];
                  final pct = widget.total > 0 ? e.value / widget.total * 100 : 0.0;
                  final isTouched = i == _touched;
                  final color = _getMajorColor(e.key);
                  return PieChartSectionData(
                    value: e.value.toDouble(),
                    title: isTouched ? '${pct.toStringAsFixed(1)}%' : '',
                    titleStyle: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white),
                    radius: isTouched ? 62 : 50,
                    color: color,
                    gradient: LinearGradient(
                        colors: [color, color.withValues(alpha: 0.7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(entries.length, (i) {
                final e = entries[i];
                final pct = widget.total > 0 ? e.value / widget.total * 100 : 0.0;
                final color = _getMajorColor(e.key);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Container(
                          width: 10,
                          height: 10,
                          decoration:
                              BoxDecoration(color: color, shape: BoxShape.circle)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_fullName(e.key),
                                style: GoogleFonts.inter(
                                    color: AppColors.textDark,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                            Text('${e.value} students · ${pct.toStringAsFixed(1)}%',
                                style: GoogleFonts.inter(
                                    color: AppColors.textLight,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500)),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Level Bar Chart Card ──
class _LevelBarCard extends StatelessWidget {
  final Map<int, int> levelCounts;
  const _LevelBarCard({required this.levelCounts});

  Color _getLevelColor(int level) {
    switch (level) {
      case 1:
        return const Color(0xFF4F7CFF);
      case 2:
        return const Color(0xFF6B93FF);
      case 3:
        return const Color(0xFF8BA9FF);
      case 4:
        return const Color(0xFFA5BFFF);
      default:
        return const Color(0xFF4F7CFF);
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxVal = levelCounts.values.isEmpty
        ? 1.0
        : levelCounts.values.reduce((a, b) => a > b ? a : b).toDouble();

    return _ChartCard(
      child: SizedBox(
        height: 180,
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: (maxVal * 1.25).ceilToDouble(),
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                tooltipRoundedRadius: 10,
                getTooltipItem: (group, gIdx, rod, rodIdx) {
                  return BarTooltipItem(
                    '${rod.toY.toInt()} students',
                    GoogleFonts.inter(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 12),
                  );
                },
              ),
            ),
            titlesData: FlTitlesData(
              show: true,
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (v, _) => Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text('Level ${v.toInt()}',
                        style: GoogleFonts.inter(
                            color: AppColors.textDark,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                  ),
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 32,
                  getTitlesWidget: (v, _) => Text(
                    v.toInt().toString(),
                    style: GoogleFonts.inter(
                        color: AppColors.textLight, fontSize: 10),
                  ),
                ),
              ),
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: (maxVal / 4).ceilToDouble().clamp(1, double.infinity),
              getDrawingHorizontalLine: (_) => FlLine(
                color: AppColors.border,
                strokeWidth: 1,
                dashArray: [4, 4],
              ),
            ),
            borderData: FlBorderData(show: false),
            barGroups: List.generate(4, (i) {
              final level = i + 1;
              final count = (levelCounts[level] ?? 0).toDouble();
              final color = _getLevelColor(level);
              return BarChartGroupData(
                x: level,
                barRods: [
                  BarChartRodData(
                    toY: count,
                    width: 28,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                    gradient: LinearGradient(
                      colors: [color.withValues(alpha: 0.7), color],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                    backDrawRodData: BackgroundBarChartRodData(
                      show: true,
                      toY: (maxVal * 1.25).ceilToDouble(),
                      color: AppColors.backgroundLight,
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}

// ── Line Chart Card (Enrollment Trend) ──
class _LineChartCard extends StatelessWidget {
  final Map<String, int> entryYearCounts;
  const _LineChartCard({required this.entryYearCounts});

  @override
  Widget build(BuildContext context) {
    final sorted = entryYearCounts.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    if (sorted.isEmpty) return _EmptyChart();

    final spots = List.generate(sorted.length, (i) {
      return FlSpot(i.toDouble(), sorted[i].value.toDouble());
    });
    final maxY = sorted.map((e) => e.value).reduce((a, b) => a > b ? a : b).toDouble();
    const color = Color(0xFF4F7CFF);

    return _ChartCard(
      child: SizedBox(
        height: 180,
        child: LineChart(
          LineChartData(
            minY: 0,
            maxY: (maxY * 1.3).ceilToDouble(),
            lineTouchData: LineTouchData(
              touchTooltipData: LineTouchTooltipData(
                tooltipRoundedRadius: 10,
                getTooltipItems: (spots) => spots
                    .map((s) => LineTooltipItem(
                          '${sorted[s.x.toInt()].key}\n${s.y.toInt()} students',
                          GoogleFonts.inter(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600),
                        ))
                    .toList(),
              ),
            ),
            titlesData: FlTitlesData(
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: 1,
                  getTitlesWidget: (v, _) {
                    final idx = v.toInt();
                    if (idx < 0 || idx >= sorted.length) return const SizedBox();
                    return Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(sorted[idx].key,
                          style: GoogleFonts.inter(
                              color: AppColors.textDark,
                              fontSize: 11,
                              fontWeight: FontWeight.w600)),
                    );
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 32,
                  getTitlesWidget: (v, _) => Text(
                    v.toInt().toString(),
                    style: GoogleFonts.inter(
                        color: AppColors.textLight, fontSize: 10),
                  ),
                ),
              ),
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              getDrawingHorizontalLine: (_) => FlLine(
                color: AppColors.border,
                strokeWidth: 1,
                dashArray: [4, 4],
              ),
            ),
            borderData: FlBorderData(show: false),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                curveSmoothness: 0.35,
                color: color,
                barWidth: 3,
                isStrokeCapRound: true,
                dotData: FlDotData(
                  show: true,
                  getDotPainter: (s, pct, bar, idx) => FlDotCirclePainter(
                    radius: 5,
                    color: color,
                    strokeWidth: 2,
                    strokeColor: Colors.white,
                  ),
                ),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    colors: [
                      color.withValues(alpha: 0.25),
                      color.withValues(alpha: 0.0),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Staff Ratio Card ──
class _StaffRatioCard extends StatelessWidget {
  final double facPct;
  final double taPct;
  final int totalFaculty;
  final int totalTA;
  const _StaffRatioCard(
      {required this.facPct,
      required this.taPct,
      required this.totalFaculty,
      required this.totalTA});

  @override
  Widget build(BuildContext context) {
    return _ChartCard(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _RatioLegend('Faculty', '${facPct.toStringAsFixed(1)}%', const Color(0xFF6B93FF)),
              const SizedBox(width: 24),
              _RatioLegend('TAs', '${taPct.toStringAsFixed(1)}%', const Color(0xFF8BA9FF)),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Row(
              children: [
                Flexible(
                  flex: (facPct * 10).toInt().clamp(1, 1000),
                  child: Container(
                    height: 22,
                    decoration: const BoxDecoration(
                      color: Color(0xFF6B93FF),
                    ),
                  ),
                ),
                Flexible(
                  flex: (taPct * 10).toInt().clamp(1, 1000),
                  child: Container(
                    height: 22,
                    decoration: const BoxDecoration(
                      color: Color(0xFF8BA9FF),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
              'Ratio: 1 TA for every ${totalFaculty > 0 && totalTA > 0 ? (totalFaculty / totalTA).toStringAsFixed(1) : "—"} Faculty',
              style: GoogleFonts.inter(
                  color: AppColors.textLight,
                  fontSize: 12,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _RatioLegend extends StatelessWidget {
  final String label;
  final String pct;
  final Color color;
  const _RatioLegend(this.label, this.pct, this.color);

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 6),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: GoogleFonts.inter(
                color: AppColors.textLight,
                fontSize: 12,
                fontWeight: FontWeight.w500)),
        Text(pct,
            style: GoogleFonts.inter(
                color: color, fontSize: 14, fontWeight: FontWeight.bold)),
      ]),
    ]);
  }
}

// ── Staff Bar Card ──
class _StaffBarCard extends StatelessWidget {
  final int totalFaculty;
  final int totalTA;
  const _StaffBarCard({required this.totalFaculty, required this.totalTA});

  @override
  Widget build(BuildContext context) {
    final maxY = [totalFaculty, totalTA].reduce((a, b) => a > b ? a : b).toDouble();

    return _ChartCard(
      child: SizedBox(
        height: 160,
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: (maxY * 1.3).ceilToDouble(),
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                tooltipRoundedRadius: 10,
                getTooltipItem: (group, _, rod, __) => BarTooltipItem(
                  '${rod.toY.toInt()}',
                  GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            titlesData: FlTitlesData(
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (v, _) => Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(v == 0 ? 'Faculty' : 'TAs',
                        style: GoogleFonts.inter(
                            color: AppColors.textDark,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                  ),
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 32,
                  getTitlesWidget: (v, _) => Text(
                    v.toInt().toString(),
                    style: GoogleFonts.inter(
                        color: AppColors.textLight, fontSize: 10),
                  ),
                ),
              ),
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              getDrawingHorizontalLine: (_) => FlLine(
                color: AppColors.border,
                strokeWidth: 1,
                dashArray: [4, 4],
              ),
            ),
            borderData: FlBorderData(show: false),
            barGroups: [
              BarChartGroupData(x: 0, barRods: [
                BarChartRodData(
                  toY: totalFaculty.toDouble(),
                  width: 44,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                  color: const Color(0xFF6B93FF),
                  backDrawRodData: BackgroundBarChartRodData(
                    show: true,
                    toY: (maxY * 1.3).ceilToDouble(),
                    color: AppColors.backgroundLight,
                  ),
                )
              ]),
              BarChartGroupData(x: 1, barRods: [
                BarChartRodData(
                  toY: totalTA.toDouble(),
                  width: 44,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                  color: const Color(0xFF8BA9FF),
                  backDrawRodData: BackgroundBarChartRodData(
                    show: true,
                    toY: (maxY * 1.3).ceilToDouble(),
                    color: AppColors.backgroundLight,
                  ),
                )
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Courses per Department ──
class _CoursesPerDepCard extends StatelessWidget {
  final int totalCourses;
  final int totalDepartments;
  const _CoursesPerDepCard({required this.totalCourses, required this.totalDepartments});

  @override
  Widget build(BuildContext context) {
    final avg = totalDepartments > 0 ? (totalCourses / totalDepartments) : 0.0;
    return _ChartCard(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatBubble('Total Courses', '$totalCourses', const Color(0xFF4F7CFF)),
              _StatBubble('Departments', '$totalDepartments', const Color(0xFF6B93FF)),
              _StatBubble('Avg / Dept', avg.toStringAsFixed(1), const Color(0xFF8BA9FF)),
            ],
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              height: 18,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.backgroundLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: totalDepartments > 0
                    ? (totalCourses / (totalDepartments * 20)).clamp(0.0, 1.0)
                    : 0,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFF4F7CFF),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Estimated at max capacity of 20 courses/dept',
            style: GoogleFonts.inter(color: AppColors.textLight, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _StatBubble extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatBubble(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Text(value,
            style: GoogleFonts.inter(
                color: color, fontSize: 20, fontWeight: FontWeight.bold)),
      ),
      const SizedBox(height: 6),
      Text(label,
          style: GoogleFonts.inter(
              color: AppColors.textLight,
              fontSize: 11,
              fontWeight: FontWeight.w600)),
    ]);
  }
}

// ── Generic Chart Container Card ──
class _ChartCard extends StatelessWidget {
  final Widget child;
  const _ChartCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingLG),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFF4F7CFF).withValues(alpha: 0.1),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4F7CFF).withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

// ── Empty State ──
class _EmptyChart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _ChartCard(
      child: SizedBox(
        height: 120,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.inbox_rounded,
                  size: 40, color: AppColors.textMuted.withValues(alpha: 0.4)),
              const SizedBox(height: 8),
              Text('No data available',
                  style: GoogleFonts.inter(color: AppColors.textMuted, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}
