from django.contrib.auth.decorators import login_required
from django.shortcuts import redirect

from apps.performance.workspace import hub


@login_required
def kras(request):
    return hub(request, "kras")


@login_required
def meetings_hub(request):
    return hub(request, "meetings")


@login_required
def salary(request):
    return hub(request, "salary")


@login_required
def competencies(request):
    return hub(request, "competencies")


@login_required
def overview(request):
    return redirect("performance:kras")


@login_required
def goals(request):
    return redirect("performance:kras")


@login_required
def goal_new(request):
    return redirect("/performance/kras/?view=me&form=1")


@login_required
def cycles(request):
    return redirect("performance:salary")


@login_required
def reviews(request):
    return redirect("performance:salary")


@login_required
def feedback(request):
    return redirect("performance:meetings")


@login_required
def meetings(request):
    return redirect("performance:meetings")


@login_required
def plans(request):
    return redirect("performance:kras")


@login_required
def skills(request):
    return redirect("performance:competencies")


@login_required
def career(request):
    return redirect("performance:competencies")


@login_required
def growth(request):
    return redirect("performance:competencies")
