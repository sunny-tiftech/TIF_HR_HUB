from datetime import datetime, time, timedelta

from django.utils import timezone

from apps.attendance.models import AttendanceDay, AttendancePunch, ShiftAssignment


def punches_on(employee, day):
    """Punches whose local time falls on this calendar day.

    MySQL without loaded timezone tables makes ``__date`` return nothing,
    so the window is computed in Python and compared as real timestamps.
    """
    start = timezone.make_aware(datetime.combine(day, time.min))
    return employee.punches.filter(punched_at__gte=start, punched_at__lt=start + timedelta(days=1)).order_by("punched_at")


def assignment_on(employee, day):
    return (
        ShiftAssignment.objects.filter(employee=employee, effective_from__lte=day)
        .filter(effective_to__isnull=True)
        .select_related("shift", "weekly_off")
        .order_by("-effective_from")
        .first()
        or ShiftAssignment.objects.filter(employee=employee, effective_from__lte=day)
        .select_related("shift", "weekly_off")
        .order_by("-effective_from")
        .first()
    )


def record_punch(employee, direction, source=AttendancePunch.Source.WEB, note=""):
    now = timezone.now()
    AttendancePunch.objects.create(
        employee=employee,
        punched_at=now,
        direction=direction,
        source=source,
        note=note,
        review_status="pending" if source == AttendancePunch.Source.REMOTE else "approved",
    )
    work_date = timezone.localtime(now).date()
    assignment = assignment_on(employee, work_date)
    day, _ = AttendanceDay.objects.get_or_create(
        employee=employee,
        work_date=work_date,
        defaults={
            "status": AttendanceDay.Status.WFH if source == AttendancePunch.Source.REMOTE else AttendanceDay.Status.PRESENT,
            "shift": assignment.shift if assignment else None,
        },
    )
    punches = list(punches_on(employee, work_date))
    ins = [p.punched_at for p in punches if p.direction == AttendancePunch.Direction.IN]
    outs = [p.punched_at for p in punches if p.direction == AttendancePunch.Direction.OUT]
    day.first_in = ins[0] if ins else None
    day.last_out = outs[-1] if outs else None
    day.shift = assignment.shift if assignment else day.shift
    if day.first_in and day.last_out and day.last_out > day.first_in:
        minutes = int((day.last_out - day.first_in).total_seconds() // 60)
        break_minutes = assignment.shift.break_minutes if assignment else 0
        day.worked_minutes = max(minutes - break_minutes, 0)
    off_day = work_date.weekday() >= 5
    if day.first_in and assignment and not off_day:
        local_in = timezone.localtime(day.first_in)
        start = datetime.combine(local_in.date(), assignment.shift.start_time, tzinfo=local_in.tzinfo)
        grace = timedelta(minutes=assignment.shift.grace_minutes)
        late = int((local_in - (start + grace)).total_seconds() // 60)
        day.late_minutes = max(late, 0)
    elif off_day:
        day.late_minutes = 0
        day.note = (day.note or "Worked on a weekly off. Review for comp-off or overtime.").strip()
    if day.status not in (AttendanceDay.Status.LEAVE, AttendanceDay.Status.HOLIDAY, AttendanceDay.Status.WEEK_OFF):
        day.status = AttendanceDay.Status.WFH if source == AttendancePunch.Source.REMOTE else AttendanceDay.Status.PRESENT
    if note:
        day.note = note
    day.save()
    return day
