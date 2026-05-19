import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/models/profile_models.dart';
import '../profile_colors.dart';
import 'add_experience_sheet.dart';
import 'add_education_sheet.dart';
import 'add_skill_sheet.dart';

/// Information tab — Experience, Education, Skills & Certifications timeline.
/// When [isOwnProfile] is true, shows "Add" buttons and "Edit" links.
class InformationTab extends StatelessWidget {
  const InformationTab({
    super.key,
    required this.profile,
    required this.isOwnProfile,
    this.onExperienceAdded,
    this.onEducationAdded,
    this.onSkillAdded,
  });

  final ProfileModel profile;
  final bool isOwnProfile;
  final void Function(ExperienceModel)? onExperienceAdded;
  final void Function(EducationModel)? onEducationAdded;
  final void Function(SkillModel)? onSkillAdded;

  @override
  Widget build(BuildContext context) {
    final pc = ProfileColors.of(context);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 100.h),
      child: Column(
        children: [
          // ── Experience ────────────────────────────────────────────────
          _Section(
            title: 'Experience',
            icon: Icons.work_outline_rounded,
            iconColor: const Color(0xFF7C5CFC),
            pc: pc,
            isOwnProfile: isOwnProfile,
            addLabel: 'Add Experience',
            onAdd: isOwnProfile
                ? () => showAddExperienceSheet(
                      context,
                      onAdd: (exp) => onExperienceAdded?.call(exp),
                    )
                : null,
            children: profile.experiences.isEmpty
                ? [_EmptyHint('No experience added yet', pc: pc)]
                : profile.experiences
                    .map((e) => _ExperienceCard(exp: e, pc: pc,
                          isOwnProfile: isOwnProfile))
                    .toList(),
          ),
          SizedBox(height: 16.h),

          // ── Education ─────────────────────────────────────────────────
          _Section(
            title: 'Education',
            icon: Icons.school_outlined,
            iconColor: const Color(0xFF2DC38A),
            pc: pc,
            isOwnProfile: isOwnProfile,
            addLabel: 'Add Education',
            onAdd: isOwnProfile
                ? () => showAddEducationSheet(
                      context,
                      onAdd: (edu) => onEducationAdded?.call(edu),
                    )
                : null,
            children: profile.educations.isEmpty
                ? [_EmptyHint('No education added yet', pc: pc)]
                : profile.educations
                    .map((e) => _EducationCard(edu: e, pc: pc,
                          isOwnProfile: isOwnProfile))
                    .toList(),
          ),
          SizedBox(height: 16.h),

          // ── Skills & Certifications ────────────────────────────────────
          _Section(
            title: 'Skills & Certifications',
            icon: Icons.star_outline_rounded,
            iconColor: const Color(0xFFFFB547),
            pc: pc,
            isOwnProfile: isOwnProfile,
            addLabel: 'Add Skill / Certificate',
            onAdd: isOwnProfile
                ? () => showAddSkillSheet(
                      context,
                      onAdd: (sk) => onSkillAdded?.call(sk),
                    )
                : null,
            children: profile.skills.isEmpty
                ? [_EmptyHint('No skills added yet', pc: pc)]
                : profile.skills
                    .map((s) => _SkillCard(skill: s, pc: pc,
                          isOwnProfile: isOwnProfile))
                    .toList(),
          ),
        ],
      ),
    );
  }
}

// ── Section wrapper ───────────────────────────────────────────────────────────

class _Section extends StatefulWidget {
  const _Section({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.pc,
    required this.isOwnProfile,
    required this.addLabel,
    this.onAdd,
    required this.children,
  });

  final String title;
  final IconData icon;
  final Color iconColor;
  final ProfileColors pc;
  final bool isOwnProfile;
  final String addLabel;
  final VoidCallback? onAdd;
  final List<Widget> children;

  @override
  State<_Section> createState() => _SectionState();
}

class _SectionState extends State<_Section> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final pc = widget.pc;

    return Container(
      decoration: BoxDecoration(
        color: pc.card,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: pc.isDark ? 0.2 : 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Section header ───────────────────────────────────────────
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 10.h),
              child: Row(
                children: [
                  // Icon badge
                  Container(
                    width: 36.r,
                    height: 36.r,
                    decoration: BoxDecoration(
                      color: widget.iconColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Icon(widget.icon,
                        color: widget.iconColor, size: 18.r),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: GoogleFonts.poppins(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: pc.textPrimary,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _expanded ? 0 : 0.5,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_up_rounded,
                      color: pc.textSecondary,
                      size: 20.r,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Add button (own profile only) ────────────────────────────
          if (widget.isOwnProfile && widget.onAdd != null)
            Padding(
              padding: EdgeInsets.fromLTRB(14.w, 0, 14.w, 8.h),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.onAdd,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.addLabel,
                        style: GoogleFonts.poppins(
                          fontSize: 12.sp,
                          color: pc.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Icon(
                        Icons.add_rounded,
                        size: 16.r,
                        color: pc.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // ── Expandable content ───────────────────────────────────────
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeInOut,
            child: _expanded
                ? Padding(
                    padding:
                        EdgeInsets.fromLTRB(0, 0, 14.w, 14.h),
                    child: Column(children: widget.children),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

// ── Experience card ───────────────────────────────────────────────────────────

class _ExperienceCard extends StatelessWidget {
  const _ExperienceCard({
    required this.exp,
    required this.pc,
    required this.isOwnProfile,
  });

  final ExperienceModel exp;
  final ProfileColors pc;
  final bool isOwnProfile;

  @override
  Widget build(BuildContext context) {
    return _TimelineItem(
      dateRange: '${exp.startDate} - ${exp.endDate ?? 'Present'}',
      dot: _TimelineDot(pc: pc),
      pc: pc,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  exp.jobTitle,
                  style: GoogleFonts.poppins(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: pc.textPrimary,
                  ),
                ),
              ),
              if (isOwnProfile) _EditLink(pc: pc),
            ],
          ),
          SizedBox(height: 2.h),
          Text(
            '${exp.company}  •  ${exp.location}',
            style: GoogleFonts.poppins(
              fontSize: 11.sp,
              color: pc.textSecondary,
            ),
          ),
          if (exp.description != null) ...[
            SizedBox(height: 6.h),
            Text(
              exp.description!,
              style: GoogleFonts.poppins(
                fontSize: 11.sp,
                color: pc.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Education card ────────────────────────────────────────────────────────────

class _EducationCard extends StatelessWidget {
  const _EducationCard({
    required this.edu,
    required this.pc,
    required this.isOwnProfile,
  });

  final EducationModel edu;
  final ProfileColors pc;
  final bool isOwnProfile;

  @override
  Widget build(BuildContext context) {
    return _TimelineItem(
      dateRange:
          '${edu.startDate} - ${edu.endDate ?? (edu.isCurrentlyStudying ? 'Present' : '')}',
      dot: _TimelineDot(pc: pc),
      pc: pc,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  '${edu.degree} in ${edu.fieldOfStudy}',
                  style: GoogleFonts.poppins(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: pc.textPrimary,
                  ),
                ),
              ),
              if (isOwnProfile) _EditLink(pc: pc),
            ],
          ),
          SizedBox(height: 2.h),
          Text(
            edu.school,
            style: GoogleFonts.poppins(
              fontSize: 11.sp,
              color: pc.textSecondary,
            ),
          ),
          if (edu.description != null) ...[
            SizedBox(height: 6.h),
            Text(
              edu.description!,
              style: GoogleFonts.poppins(
                fontSize: 11.sp,
                color: pc.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Skill card ────────────────────────────────────────────────────────────────

class _SkillCard extends StatelessWidget {
  const _SkillCard({
    required this.skill,
    required this.pc,
    required this.isOwnProfile,
  });

  final SkillModel skill;
  final ProfileColors pc;
  final bool isOwnProfile;

  Color get _levelColor {
    switch (skill.level) {
      case 'Advanced':
        return const Color(0xFF5B93FF);
      case 'Proficient':
        return const Color(0xFF2DC38A);
      case 'Certificate':
        return const Color(0xFFFFB547);
      default:
        return AppColors.gradientMid;
    }
  }

  @override
  Widget build(BuildContext context) {
    return _TimelineItem(
      dateRange: skill.year ?? '',
      dot: _TimelineDot(pc: pc, color: _levelColor),
      pc: pc,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Level badge
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 6.w, vertical: 1.h),
                      decoration: BoxDecoration(
                        color: _levelColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Text(
                        skill.level,
                        style: GoogleFonts.poppins(
                          fontSize: 9.sp,
                          color: _levelColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      skill.title,
                      style: GoogleFonts.poppins(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        color: pc.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              if (isOwnProfile) _EditLink(pc: pc),
            ],
          ),
          if (skill.tools != null) ...[
            SizedBox(height: 4.h),
            Text(
              skill.tools!,
              style: GoogleFonts.poppins(
                fontSize: 11.sp,
                color: pc.textSecondary,
              ),
            ),
          ],
          if (skill.issuer != null) ...[
            SizedBox(height: 2.h),
            Text(
              skill.issuer!,
              style: GoogleFonts.poppins(
                fontSize: 11.sp,
                color: pc.textMuted,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Timeline layout helpers ───────────────────────────────────────────────────

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.dateRange,
    required this.dot,
    required this.pc,
    required this.child,
  });

  final String dateRange;
  final Widget dot;
  final ProfileColors pc;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 14.w, top: 10.h),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Timeline track ───────────────────────────────────────
            Column(
              children: [
                dot,
                Expanded(
                  child: Container(
                    width: 1.5,
                    color: pc.divider,
                  ),
                ),
              ],
            ),
            SizedBox(width: 12.w),
            // ── Content ──────────────────────────────────────────────
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: 14.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (dateRange.isNotEmpty)
                      Text(
                        dateRange,
                        style: GoogleFonts.poppins(
                          fontSize: 10.sp,
                          color: pc.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    SizedBox(height: 4.h),
                    child,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineDot extends StatelessWidget {
  const _TimelineDot({required this.pc, this.color});

  final ProfileColors pc;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.gradientMid;
    return Container(
      width: 10.r,
      height: 10.r,
      decoration: BoxDecoration(
        color: c,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: c.withValues(alpha: 0.4),
            blurRadius: 6,
            spreadRadius: 1,
          ),
        ],
      ),
    );
  }
}

class _EditLink extends StatelessWidget {
  const _EditLink({required this.pc});

  final ProfileColors pc;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Edit',
              style: GoogleFonts.poppins(
                fontSize: 11.sp,
                color: pc.textSecondary,
              ),
            ),
            SizedBox(width: 3.w),
            Icon(
              Icons.edit_outlined,
              size: 12.r,
              color: pc.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint(this.text, {required this.pc});

  final String text;
  final ProfileColors pc;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(14.w, 8.h, 14.w, 4.h),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 12.sp,
          color: pc.textMuted,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }
}
