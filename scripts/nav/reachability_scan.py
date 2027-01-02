#!/usr/bin/env python3
"""P3-064: check that the 25 revived features (REV-01..25) are reachable.

An item is reachable when each of its screens is imported from lib/main.dart
and its route is registered in lib/my_app.dart. Each route and hub must match
the card that wired the item. The scan also requires that at least 25 of the
screens unreachable at the P0 baseline are now reachable, net of consolidation.

Exits 1 and names every failing item. Gaps that do not fail the gate (a dead
route key covered by a hub, no entry from the live tab shell) print as WARN;
--strict makes them fail too. Standard library only.
"""

from __future__ import annotations

import argparse
import posixpath
import re
import sys
from pathlib import Path
from typing import Iterable, NamedTuple

ROOT = Path(__file__).resolve().parents[2]
ENTRY = "main.dart"
APP = "my_app.dart"
LIVE_SHELL = "screens/tabs_view/tabs_view_material3.dart"
PACKAGE = "package:lingafriq/"
SOURCE_UNREACHABLE = 88
MIN_DROP = 25

SOCIAL = "screens/social/revived_social_screens.dart"


class Target(NamedTuple):
    route: str
    file: str
    widget: str
    original: str = ""  # baseline screen this widget replaced
    live_use: str = ""  # symbol that also counts as a live entry


class RevItem(NamedTuple):
    rev: str
    title: str
    card: str
    hub: str
    targets: tuple[Target, ...]


def _item(n, title, card, hub, route, file, widget, original=""):
    return RevItem(f"REV-{n:02d}", title, card, hub, (Target(route, file, widget, original),))


def _tip(route, file, widget, tip):
    return Target(route, f"screens/help/{file}", widget, live_use=f"FirstUseTipIds.{tip}")


ITEMS = (
    _item(1, "Tone Forge", "P3-057", "Play", "/play/tone-forge", "games/tone_forge/tone_forge_screen.dart", "ToneForgeScreen"),
    _item(2, "Conversation Analytics", "P3-055", "Speak", "/speak/coach-insights", "screens/ai_chat/conversation_analytics_screen.dart", "ConversationAnalyticsScreen"),
    RevItem("REV-03", "Words & Review dashboards", "P3-053", "Learn", (
        Target("/learn/review-dashboard", "screens/ai_chat/review_dashboard_screen.dart", "ReviewDashboardScreen"),
        Target("/learn/vocab-dashboard", "screens/ai_chat/vocabulary_dashboard_screen.dart", "VocabularyDashboardScreen"),
    )),
    _item(4, "Roleplay Completion Summary", "P3-055", "Speak", "/speak/roleplay-summary", "screens/ai_chat/roleplay_completion_summary_screen.dart", "RoleplayCompletionSummaryScreen"),
    _item(5, "Roleplay Progress Dashboard", "P3-055", "Speak", "/speak/roleplay-progress", "screens/ai_chat/roleplay_progress_dashboard_screen.dart", "RoleplayProgressDashboardScreen"),
    _item(6, "Chat Search", "P3-058", "Village", "/village/chat-search", SOCIAL, "RevivedChatSearchScreen", "screens/chat/chat_search_screen.dart"),
    _item(7, "Contact Info", "P3-058", "Village", "/village/contact-info", SOCIAL, "RevivedContactInfoScreen", "screens/chat/contact_info_screen.dart"),
    _item(8, "Moderation Tools", "P3-058", "Village", "/village/moderation", SOCIAL, "RevivedModerationScreen", "screens/chat/moderation_tools_screen.dart"),
    _item(9, "Chat Welcome & Guidelines", "P3-058", "Village", "/village/chat-welcome", SOCIAL, "RevivedChatWelcomeScreen", "screens/chat/welcome_screen.dart"),
    _item(10, "Lesson Item Verification", "P3-060", "Village", "/village/verify", "screens/contribute/lesson_item_verification_screen.dart", "LessonItemVerificationScreen"),
    _item(11, "Native Speaker Contribution", "P3-060", "Village", "/village/contribute", "screens/contribute/native_speaker_contribution_screen.dart", "NativeSpeakerContributionScreen"),
    _item(12, "Game Mastery Results", "P3-057", "Play", "/play/mastery-results", "screens/games/game_mastery_results_screen.dart", "GameMasteryResultsScreen"),
    _item(13, "Teacher Classroom Dashboard", "P3-060", "Village", "/village/school/teacher", "screens/gamification/classroom_dashboard_screen.dart", "ClassroomDashboardScreen"),
    _item(14, "Daily Challenges", "P3-054", "Today", "/today/daily-challenges", "screens/goals/daily_challenges_screen.dart", "DailyChallengesScreen"),
    RevItem("REV-15", "First-use tips", "P3-054", "Today", (
        _tip("/help/features-tip", "feature_preloader_screen.dart", "FeaturesHelpPreloader", "features"),
        _tip("/help/games-tip", "games_preloader.dart", "GamesPreloader", "games"),
        _tip("/help/gamification-tip", "gamification_preloader.dart", "GamificationPreloader", "gamification"),
        _tip("/help/polie-tip", "polie_preloader.dart", "PoliePreloader", "polie"),
    )),
    _item(16, "Lesson Recap", "P3-053", "Learn", "/learn/recap", "screens/learning/lesson_recap_screen.dart", "LessonRecapScreen"),
    _item(17, "Offline Downloads", "P3-053", "Learn", "/learn/downloads", "providers/offline_download_provider.dart", "OfflineDownloadsScreen"),
    _item(18, "Global Handle edit", "P3-061", "Me", "/me/handle", "screens/profile/global_handle_edit_screen.dart", "GlobalHandleEditScreen"),
    _item(19, "Review Rush", "P3-053", "Learn", "/learn/review-rush", "screens/review/gamified_review_screen.dart", "GamifiedReviewScreen"),
    _item(20, "Social Audio Following", "P3-059", "Village", "/village/radio/following", "screens/social_audio/following_screen.dart", "FollowingScreen"),
    _item(21, "Scheduled Sessions", "P3-059", "Village", "/village/radio/scheduled", "screens/social_audio/scheduled_sessions_screen.dart", "ScheduledSessionsScreen"),
    _item(22, "Family/Guardian Dashboard", "P3-063", "Me", "/me/family", SOCIAL, "RevivedFamilyDashboardScreen", "screens/subscription/family_dashboard_screen.dart"),
    _item(23, "Subscription", "P3-062", "Me", "/me/plus", SOCIAL, "PlusEntryScreen", "screens/subscription/subscription_screen.dart"),
    _item(24, "About Us", "P3-061", "Me", "/me/about", "screens/tabs_view/profile/about_us_screen.dart", "AboutUsScreen"),
    _item(25, "Shadowing", "P3-056", "Speak", "/speak/shadowing", "screens/tutor/shadowing_exercise_screen.dart", "ShadowingExerciseScreen"),
)

# Files often imported only for constants or providers. The live walk enters
# them only when the importer uses one of these entry symbols.
LIVE_ENTRIES = {
    "screens/tabs_view/tabs_view.dart": ("TabsView",),
    "screens/tabs_view/profile/profile_tab.dart": ("ProfileTab",),
    "screens/tabs_view/home/home_tab.dart": ("HomeTab",),
    "screens/tabs_view/home/home_tab_material3.dart": ("HomeTabMaterial3",),
    "screens/learn/words_tab.dart": ("WordsTab",),
    "navigation/app_shell.dart": ("AppShell",),
    "navigation/hub_learn.dart": ("LearnHub",),
    "screens/learning/learn_hub_pages.dart": ("buildLearnPage", "openExistingLearnScreen"),
    "navigation/hub_me.dart": ("MeHub", "openMeHub"),
    "navigation/hub_speak.dart": ("SpeakHub",),
    "navigation/hub_village.dart": ("VillageHub",),
}

# Map dispatchers in VILLAGE_NAV: method -> (map screen, pattern for its labels).
# A dispatcher's default branch is dead while every label has its own case.
VILLAGE_NAV = "navigation/village_navigation.dart"
MAP_DISPATCHERS = {
    "enterLanguageVillagePlace": ("screens/social/language_villages_screen.dart", r"\brouteName:\s*"),
    "enterSwahiliMapBuilding": ("screens/village/swahili_village_map_screen.dart", r"\b_Building\(\s*"),
}

# Screens handled by consolidation cards P3-065..P3-071.
CONSOLIDATED = (
    "examples/", "screens/examples/", "games/gamekit/", "games/proverb_unlocker/",
    "screens/classroom/", "screens/onboarding/", "screens/practice/", "screens/ugc/",
    "screens/live_translate/", "screens/ai_chat/ai_chat_screen",
    "screens/ai_chat/conversation_enhanced_screen.dart",
    "screens/ai_chat/enhanced_translation_screen.dart",
    "screens/chat/global_chat_screen.dart", "screens/games/game_start_guide_screen.dart",
    "screens/games/universal_loading_screen.dart", "screens/games/victory_results_screen.dart",
)

# Screen files unreachable from lib/main.dart at 9d90628f (P0-INT-08).
BASELINE = tuple("""
examples/integrated_screen_example.dart
games/gamekit/universal_game_screen.dart
games/proverb_unlocker/proverb_unlocker_screen.dart
games/tone_forge/tone_forge_screen.dart
screens/ai_chat/ai_chat_screen.dart
screens/ai_chat/ai_chat_screen_new.dart
screens/ai_chat/ai_chat_screen_with_tracking.dart
screens/ai_chat/ai_language_selection_screen.dart
screens/ai_chat/conversation_analytics_screen.dart
screens/ai_chat/conversation_enhanced_screen.dart
screens/ai_chat/enhanced_translation_screen.dart
screens/ai_chat/review_dashboard_screen.dart
screens/ai_chat/roleplay_completion_summary_screen.dart
screens/ai_chat/roleplay_progress_dashboard_screen.dart
screens/ai_chat/roleplay_scenario_selection_screen.dart
screens/ai_chat/tutor_progress_dashboard_screen.dart
screens/ai_chat/vocabulary_dashboard_screen.dart
screens/auth/login_screen.dart
screens/auth/save_progress_screen.dart
screens/auth/sign_up_screen.dart
screens/chat/chat_search_screen.dart
screens/chat/classroom_chat_livekit_screen.dart
screens/chat/community_chat_screen.dart
screens/chat/community_chat_screen_material3.dart
screens/chat/contact_info_screen.dart
screens/chat/global_chat_screen.dart
screens/chat/moderation_tools_screen.dart
screens/chat/private_chat_screen_material3.dart
screens/chat/welcome_screen.dart
screens/classroom/classroom_session_screen.dart
screens/classroom/live_classroom_mobile_screen.dart
screens/classroom/live_classroom_screen.dart
screens/contribute/lesson_item_verification_screen.dart
screens/contribute/native_speaker_contribution_screen.dart
screens/curriculum/curriculum_screen.dart
screens/dashboard/modern_dashboard_screen.dart
screens/examples/errorhandler_integration_example.dart
screens/examples/performance_utilities_example.dart
screens/feed/post_detail_clean_screen.dart
screens/feed/post_detail_screen.dart
screens/games/game_mastery_results_screen.dart
screens/games/game_start_guide_screen.dart
screens/games/language_games_screen.dart
screens/games/universal_loading_screen.dart
screens/games/victory_results_screen.dart
screens/gamification/classroom_dashboard_screen.dart
screens/global/global_progress_screen.dart
screens/goals/daily_challenges_screen.dart
screens/help/feature_preloader_screen.dart
screens/help/games_preloader.dart
screens/help/gamification_preloader.dart
screens/help/polie_preloader.dart
screens/learning/lesson_recap_screen.dart
screens/magazine/culture_magazine_screen.dart
screens/offline/offline_content_screen.dart
screens/onboarding/enhanced_onboarding_flow_screen.dart
screens/onboarding/kijiji_onboarding_screen.dart
screens/onboarding/modern_onboarding_screen.dart
screens/onboarding/onboarding_screen.dart
screens/onboarding/placement_quiz_screen.dart
screens/practice/conversation_practice_screen.dart
screens/practice/pronunciation_practice_screen.dart
screens/practice/tone_drill_screen.dart
screens/profile/global_handle_edit_screen.dart
screens/profile/user_profile_screen.dart
screens/review/gamified_review_screen.dart
screens/settings/settings_screen.dart
screens/social/global_people_search_screen.dart
screens/social_audio/following_screen.dart
screens/social_audio/scheduled_sessions_screen.dart
screens/subscription/family_dashboard_screen.dart
screens/subscription/subscription_screen.dart
screens/tabs_view/profile/about_us_screen.dart
screens/tutor/curriculum_viewer_screen.dart
screens/tutor/listening_quiz_screen.dart
screens/tutor/shadowing_exercise_screen.dart
screens/ugc/create_quiz_screen_enhanced.dart
screens/ugc/create_story_screen_enhanced.dart
screens/vocabulary/vocabulary_flashcard_screen.dart
""".split())

NON_SCREEN_DIRS = ("utils/", "widgets/", "providers/", "models/", "services/")
SCREEN_CLASS = re.compile(r"class\s+[A-Z]\w*Screen\w*\s+extends")
DIRECTIVE = re.compile(r"^[ \t]*(?:import|export|part)\s+(?!of\b)([^;]+);", re.M)
URI = re.compile(r"""['"]([^'"]+)['"]""")
BLOCK_COMMENT = re.compile(r"/\*.*?\*/", re.S)
LINE_COMMENT = re.compile(r"^[ \t]*//.*$", re.M)
CLASS = re.compile(r"^(?:abstract\s+|final\s+|base\s+|sealed\s+)*class\s+(\w+)", re.M)
CONST = re.compile(r"static\s+const\s+(?:String\s+)?(\w+)\s*=\s*'([^']*)'")
ROUTE_TABLE = "final routes = <String, WidgetBuilder>{"
ROUTE_KEY = re.compile(r"^[ \t]*(?:'([^']+)'|(\w+)\.(\w+))\s*:\s*\(", re.M)
PUSHED = re.compile(r"push\w*Named(?:<[^>]*>)?\(\s*(?:\w+,\s*)?(?:'/?\$\{)?(?:'/?([\w/-]+)'|(\w+\.\w+))")
BUILT = re.compile(r"\b([A-Z]\w*)(?:\.\w+)?\s*\(")
LITERAL = r"""(?:'([^']*)'|"([^"]*)")"""
CASE = re.compile(rf"\bcase\s+{LITERAL}\s*:")
DEFAULT_BRANCH = re.compile(r"\bdefault\s*:.*?(?=\n\s*\})", re.S)
HELPER = re.compile(r"^(?:void|Future<[^>]*>)\s+(\w+)\(", re.M)


def strip_comments(text: str) -> str:
    return BLOCK_COMMENT.sub("", LINE_COMMENT.sub("", text))


def load_sources(root: Path) -> dict[str, str]:
    lib = root / "lib"
    return {
        p.relative_to(lib).as_posix(): strip_comments(p.read_text(encoding="utf-8", errors="replace"))
        for p in lib.rglob("*.dart")
    }


def build_graph(sources: dict[str, str]) -> dict[str, set[str]]:
    graph: dict[str, set[str]] = {}
    for path, text in sources.items():
        edges = graph[path] = set()
        for directive in DIRECTIVE.findall(text):
            for uri in URI.findall(directive):
                if uri.startswith(PACKAGE):
                    target = uri[len(PACKAGE):]
                elif ":" in uri:
                    continue
                else:
                    target = posixpath.normpath(posixpath.join(posixpath.dirname(path), uri))
                if target in sources:
                    edges.add(target)
    return graph


def builds(text: str, widget: str) -> bool:
    """True when text constructs widget, directly or through a named constructor."""
    return re.search(rf"\b{widget}(?:\.\w+)?\s*\(", text) is not None


def walk(graph, entry, allow=lambda src, dst: True) -> set[str]:
    if entry not in graph:
        return set()
    seen, queue = {entry}, [entry]
    while queue:
        src = queue.pop()
        for dst in graph[src] - seen:
            if allow(src, dst):
                seen.add(dst)
                queue.append(dst)
    return seen


def _labels(pattern, text) -> set[str]:
    return {single or double for single, double in re.findall(pattern, text)}


def without_dead_fallbacks(text: str, sources) -> str:
    """Drop default branches of map dispatchers that no map label can reach."""
    for method, (screen, label) in MAP_DISPATCHERS.items():
        body = re.search(rf"static void {method}\(.*?(?=\n  \}}\n)", text, re.S)
        labels = _labels(label + LITERAL, sources.get(screen, ""))
        if body and labels and labels <= _labels(CASE, body.group()):
            kept = DEFAULT_BRANCH.sub("", body.group())
            text = text[:body.start()] + kept + text[body.end():]
    return text


def live_walk(sources, graph, routes, constants) -> tuple[set[str], set[str]]:
    """Files and named routes a learner can open from the live tab shell."""
    def allow(src, dst):
        if dst in (APP, ENTRY):
            return False
        entries = LIVE_ENTRIES.get(dst)
        return entries is None or any(builds(sources[src], e) for e in entries)

    owner = {c: p for p in graph.get(APP, ()) for c in CLASS.findall(sources[p])}
    opened: set[str] = set()
    seen: set[str] = set()
    queue = [LIVE_SHELL]
    while queue:
        found = walk(graph, queue.pop(), lambda s, d: d not in seen and allow(s, d))
        seen |= found
        for path in found:
            text = sources[path]
            if path == VILLAGE_NAV:
                text = without_dead_fallbacks(text, sources)
            pushed = {lit or constants.get(ref, "").lstrip("/") for lit, ref in PUSHED.findall(text)}
            for name in pushed & routes.keys() - opened:
                opened.add(name)
                for widget in BUILT.findall(routes[name]):
                    dst = owner.get(widget)
                    if dst and dst not in seen and allow_route(dst, routes[name]):
                        queue.append(dst)
    return seen, opened


def allow_route(dst, builder) -> bool:
    entries = LIVE_ENTRIES.get(dst)
    return entries is None or any(builds(builder, e) for e in entries)


def route_constants(sources, files: Iterable[str]) -> dict[str, str]:
    constants = {}
    for path in files:
        text = sources.get(path, "")
        classes = list(CLASS.finditer(text))
        for i, cls in enumerate(classes):
            end = classes[i + 1].start() if i + 1 < len(classes) else len(text)
            for name, value in CONST.findall(text[cls.end():end]):
                constants[f"{cls.group(1)}.{name}"] = value
    return constants


def parse_routes(app: str, constants: dict[str, str]) -> dict[str, str]:
    """Map each registered key to the builder source that follows it."""
    start = app.find(ROUTE_TABLE)
    if start < 0:
        raise ValueError(f"lib/{APP} has no named-route table")
    end = app.find("\n  };", start)
    body = app[start:end if end > 0 else len(app)]
    keys = list(ROUTE_KEY.finditer(body))
    routes = {}
    for i, key in enumerate(keys):
        name = key.group(1) or constants.get(f"{key.group(2)}.{key.group(3)}")
        if name is not None:
            stop = keys[i + 1].start() if i + 1 < len(keys) else len(body)
            routes[name] = body[key.end():stop]
    return routes


def card_problems(root: Path, item: RevItem) -> list[str]:
    path = root / "docs/build/cards/P3" / f"{item.card}.yaml"
    if not path.is_file():
        return [f"card {item.card} is missing"]
    text = path.read_text(encoding="utf-8")
    problems = []
    if not re.search(rf"^- {item.rev}\s*$", text, re.M):
        problems.append(f"{item.card} does not list {item.rev}")
    match = re.search(r"- id: AC1\s+text:(.*?)(?=\n- id:|\n\S|\Z)", text, re.S)
    ac1 = " ".join(match.group(1).split()) if match else ""
    if f"hub {item.hub}," not in ac1:
        problems.append(f"hub {item.hub} does not match {item.card}")
    listed = set(re.findall(r"(?<![\w/])/[a-z0-9/-]+", ac1))
    for target in item.targets:
        # P3-054 names the tips in prose and gives them no route.
        if target.live_use and "first-use tips" in ac1:
            continue
        if target.route not in listed:
            problems.append(f"route {target.route} is not in {item.card}")
    return problems


def has_live_entry(target: Target, sources, live: set[str]) -> bool:
    for path in live:
        if path == target.file or path == "widgets/first_use_tip.dart":
            continue
        text = sources[path]
        if target.live_use and re.search(rf"\b{re.escape(target.live_use)}\b", text):
            return True
        if target.widget not in text or not builds(text, target.widget):
            continue
        if not path.startswith("utils/"):
            return True
        # A navigation helper counts only when the helper itself is called.
        helpers = list(HELPER.finditer(text))
        for i, helper in enumerate(helpers):
            end = helpers[i + 1].start() if i + 1 < len(helpers) else len(text)
            if builds(text[helper.end():end], target.widget) and any(
                other != path and builds(sources[other], helper.group(1)) for other in live
            ):
                return True
    return False


def check_target(item, target, sources, reached, live, opened, routes) -> tuple[list[str], list[str]]:
    text = sources.get(target.file)
    if text is None or not re.search(rf"\bclass\s+{target.widget}\b", text):
        return [f"{target.widget} not found in lib/{target.file}"], []
    if target.file not in reached:
        return [f"lib/{target.file} is unreachable from lib/{ENTRY}"], []
    key = target.route.lstrip("/")
    dead = key not in routes and target.route in routes
    builder = routes.get(target.route if dead else key)
    if builder is None:
        return [f"route {target.route} is not registered in lib/{APP}"], []
    if not builds(builder, target.widget):
        return [f"route {target.route} does not build {target.widget}"], []
    warnings = []
    if dead:
        hub = f"navigation/hub_{item.hub.lower()}.dart"
        problem = f"route key '{target.route}' never matches in lib/{APP}"
        if hub not in reached or not builds(sources[hub], target.widget):
            return [problem], []
        warnings.append(f"{problem}; only lib/{hub} opens it")
    if live and key not in opened and not has_live_entry(target, sources, live):
        warnings.append(f"{target.route} has no entry from the live tab shell")
    return [], warnings


def is_screen(path: str, text: str) -> bool:
    if path.startswith(NON_SCREEN_DIRS):
        return False
    return bool(SCREEN_CLASS.search(text)) or path.endswith("_screen.dart") or "preloader" in path


def net_drop(baseline, reached, replaced: set[str]) -> int:
    """Baseline screens now reachable, ignoring consolidated and deleted ones."""
    return sum(
        1 for path in baseline
        if not path.startswith(CONSOLIDATED) and (path in reached or path in replaced)
    )


def run(root: Path, items=ITEMS, baseline=BASELINE, minimum=MIN_DROP, strict=False) -> int:
    sources = load_sources(root)
    if ENTRY not in sources:
        print(f"FAIL lib/{ENTRY} is missing", file=sys.stderr)
        return 1
    graph = build_graph(sources)
    reached = walk(graph, ENTRY)
    files = {t.file for item in items for t in item.targets} | graph.get(APP, set())
    constants = route_constants(sources, files | {p for p in sources if p.startswith("navigation/")})
    routes = parse_routes(sources[APP], constants) if APP in sources else {}
    live, opened = live_walk(sources, graph, routes, constants)

    failures, warnings, replaced, ok = [], [], set(), 0
    for item in items:
        problems = card_problems(root, item)
        for target in item.targets:
            errors, notes = check_target(item, target, sources, reached, live, opened, routes)
            problems += errors
            warnings += [f"{item.rev} {item.title}: {n}" for n in notes]
            if not errors and target.original:
                replaced.add(target.original)
        failures += [f"{item.rev} {item.title}: {p}" for p in problems]
        ok += not problems
        listing = ", ".join(t.route for t in item.targets)
        print(f"{'FAIL' if problems else 'ok  '} {item.rev} {item.hub:<8} {listing} ({item.card})")

    drop = net_drop(baseline, reached, replaced)
    if drop < minimum:
        failures.append(f"unreachable screens fell by {drop} net of consolidation, need {minimum}")
    current = sum(1 for p, t in sources.items() if p not in reached and is_screen(p, t))
    print(f"{ok}/{len(items)} REV items reachable from lib/{ENTRY}")
    print(f"Unreachable screens: {SOURCE_UNREACHABLE} -> {SOURCE_UNREACHABLE - drop} "
          f"(-{drop} net of consolidation, {len(replaced - reached)} via replacement screens)")
    print(f"Unreachable screen files in lib/ today, including later additions: {current}")
    if strict:
        failures += warnings
    else:
        for warning in warnings:
            print(f"WARN {warning}")
    for failure in failures:
        print(f"FAIL {failure}", file=sys.stderr)
    return 1 if failures else 0


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--root", type=Path, default=ROOT)
    parser.add_argument("--strict", action="store_true", help="fail on warnings too")
    args = parser.parse_args(argv)
    try:
        return run(args.root, strict=args.strict)
    except ValueError as error:
        print(f"FAIL {error}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
