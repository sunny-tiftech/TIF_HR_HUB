from decimal import Decimal, ROUND_HALF_UP

Q = Decimal("0.01")


def money(value):
    if value is None or value == "":
        return Decimal("0.00")
    return Decimal(str(value)).quantize(Q, rounding=ROUND_HALF_UP)


def inr(value):
    if value is None or value == "":
        return "—"
    amount = money(value)
    sign = "-" if amount < 0 else ""
    whole, frac = f"{abs(amount):.2f}".split(".")
    if len(whole) > 3:
        head, tail = whole[:-3], whole[-3:]
        groups = []
        while head:
            groups.append(head[-2:])
            head = head[:-2]
        whole = ",".join(reversed(groups)) + "," + tail
    return f"{sign}₹{whole}.{frac}"


def dmy(value):
    if not value:
        return "—"
    return value.strftime("%d %b %Y")


def dmy_hm(value):
    if not value:
        return "—"
    from django.utils import timezone

    if getattr(value, "tzinfo", None) is not None:
        value = timezone.localtime(value)
    if hasattr(value, "hour"):
        return value.strftime("%d %b %Y %H:%M")
    return value.strftime("%d %b %Y")
