# HoopKernel — Coach Recruitment & TestFlight Onboarding

## 📞 Coach Recruitment Script (Text/WhatsApp/Email)

### Cold Outreach (Copy-Paste Ready)

> **Subject: Free iOS app analyzes shooting form — need 5 players for beta**
>
> Hey Coach [Name],
>
> I'm building **HoopKernel** — an iPhone app that uses the camera to analyze basketball shooting/dribbling form and gives real-time cues like *"Your right elbow flared 12° — tuck it."*
>
> **What I need:** 5 of your players to test it for 2 weeks (5 min/day during practice).
>
> **What they get:**
> - Free lifetime access when we launch ($19/mo value)
> - Personalized form analysis on every shot/drill
> - Exportable CSV data you can review
>
> **What you do:** Send TestFlight link to 5 players. That's it. I handle onboarding.
>
> **No cost. No commitment. Just feedback.**
>
> Interested? Reply "YES" and I'll send the TestFlight link + 2-min Loom walkthrough.
>
> Thanks,
> [Your Name]
> HoopKernel founder

---

### Follow-up (If No Reply in 48h)

> Hey Coach, just floating this to the top — still have 3 beta spots open for your program. Free lifetime access for your players who test. Let me know if you want in.

---

### Warm Intro (If You Have a Connection)

> [Mutual Contact] suggested I reach out. Building an iOS app that gives players real-time form cues from their phone camera ("elbow flared 12°"). Need 5 players to beta test for 2 weeks — free lifetime access in exchange. You in?

---

## 🎯 Target Coach Profile (Prioritize These)

| Tier | Profile | Why | How to Find |
|------|---------|-----|-------------|
| **1** | HS Varsity Head Coach | Authority, 15+ players, structured practice | MaxPreps, Twitter, school website |
| **2** | AAU/Club Director | Multiple teams, player development focus | AAU websites, tournament programs |
| **3** | Skills Trainer (Private) | 1-on-1, tech-forward, early adopter | Instagram (#basketballtrainer), Trainerize |
| **4** | Former College Player / Coach | Credibility, network | LinkedIn, alumni directories |

**Goal:** Text 10 coaches → Get 3 "YES" → 15 players minimum (need 50 for stats)

---

## 📱 TestFlight Onboarding Flow

### For You (Setup — 10 min)

1. **App Store Connect:**
   - Create TestFlight group: "Beta Coaches"
   - Add 50 tester slots (internal + external)
   - Set "Test Information" → "What to Test": *"Record 5+ sessions per drill. Vote 👍/👎 on each cue."*

2. **Build & Upload:**
   ```bash
   # In HoopKernel directory
   xcodebuild -scheme HoopKernel -configuration Release \
     -archivePath build/HoopKernel.xcarchive archive
   xcrun altool --upload-app -f build/HoopKernel.xcarchive \
     -t ios -u YOUR_APPLE_ID -p APP_SPECIFIC_PASSWORD
   ```

3. **TestFlight Config:**
   - Automatic distribution: ON
   - Notify testers: ON
   - Testing criteria: "Must have iPhone 12+ and access to basketball court"

---

### For Coach (Loom Script — Record This Once)

> **Loom Title:** "HoopKernel Beta — Coach Walkthrough (2 min)"
>
> **Script:**
> 1. "Thanks for testing HoopKernel! Here's your 2-minute setup."
> 2. Show TestFlight email → "Install TestFlight, then redeem this code: [CODE]"
> 3. Open app → "Pick your drill: Free Throw, Catch-and-Shoot 3, or 2-Ball Dribble"
> 4. Select handedness → "Right-handed or left-handed"
> 5. Camera screen → "Prop phone on tripod/bench at 10ft, 45° angle. Tap 'Start Session'"
> 6. Player shoots/dribbles → "App speaks cues: 'Your right elbow flared 12° — tuck it'"
> 7. End session → "Rate cue: 👍 Helpful or 👎 Not helpful. That's it."
> 8. History tab → "All sessions saved. Export CSV anytime."
> 9. "Questions? Text me at [your number]. Thanks!"

---

### For Players (Auto-sent via TestFlight)

> **TestFlight Description:**
> HoopKernel Beta — Real-time basketball form analysis from your iPhone camera.
>
> **How to test:**
> 1. Install TestFlight → Redeem code from your coach
> 2. Open app → Select drill + handedness
> 3. Prop phone on tripod/bench (10ft, 45° angle)
> 4. Tap "Start" → Perform drill → Hear cues
> 5. Tap "End" → Vote 👍/👎 on each cue
> 6. Do 5+ sessions over 2 weeks
>
> **Requirements:** iPhone 12+, iOS 17+, basketball court access
> **Feedback:** Text [your number] with bugs/suggestions
> **Reward:** Free lifetime Pro ($19/mo) when we launch

---

## 📊 Coach Onboarding Checklist (Copy to Notion/Google Sheet)

| Coach | Program | Contact | Status | Players Added | TestFlight Link Sent | Loom Sent | Week 1 Check-in | Week 2 Check-in |
|-------|---------|---------|--------|---------------|---------------------|-----------|-----------------|-----------------|
| Coach A | Lincoln HS Varsity | 555-0101 | 🟢 Committed | 5 | ✅ | ✅ | | |
| Coach B | Midwest Elite AAU | 555-0102 | 🟡 Pending | - | | | | |
| Coach C | ProForm Skills | 555-0103 | 🟢 Committed | 5 | ✅ | ✅ | | |
| Coach D | Westside AAU | 555-0104 | 🔴 Ghosted | - | | | | |
| Coach E | State University Asst. | 555-0105 | 🟢 Committed | 5 | ✅ | ✅ | | |

---

## 📅 Week 1 & 2 Check-in Templates

### Day 3 Check-in (Text Coach)

> Hey Coach — Day 3 check. How's HoopKernel going?
>
> Quick pulse:
> - Any crashes? (Reply "CRASH" + screenshot)
> - Players actually using it? (Y/N)
> - Cue quality: "Helpful" or "Annoying"?
>
> Text me anytime. Thanks!

### Day 7 Check-in (Call or Longer Text)

> Week 1 done! Quick questions:
> 1. How many sessions logged by your players? (App shows in History tab)
> 2. Any drill they *hate* or *love*?
> 3. Cue accuracy — are the angles making sense?
> 4. One thing you'd change?
>
> Thanks for the real feedback — this shapes the product.

### Day 14 (Final) — Decision Gate

> Beta complete! Final ask:
> - Export CSV from one player's History → email to me
> - 1-sentence: "Would you pay $19/mo for this?" (Honest answer)
> - Referral: 1 other coach who needs this?
>
> Free lifetime access locked in for your players. Appreciate you!

---

## 🎁 Beta Rewards (Automate in RevenueCat)

| Milestone | Reward |
|-----------|--------|
| 1st session | "Beta Tester" badge in app |
| 5 sessions | Free lifetime Pro ($19/mo) |
| 10 sessions + CSV export | "Founding Athlete" badge + early access to Pro Overlay |
| Coach referral signs up | Extra 3 months free for all their players |

---

## 🚨 Escalation Paths

| Issue | Response |
|-------|----------|
| App crashes on launch | "Delete & reinstall from TestFlight. If persists, send crash log (Settings → Privacy → Analytics → Share). I'll push hotfix in 2hrs." |
| "Cues are wrong" | "Which drill? What joint? Text me a screenshot of the session. I'll adjust angle specs." |
| Camera won't focus | "Tap screen to set focus. Ensure 10ft distance. Clean lens. Try 45° angle." |
| Coach ghosts | 48h → follow-up. 1 week → replace with next coach on list. |
| Player drops out | No pressure — need 50 total sessions, not 50 players. Recruit 1 more. |

---

## 📈 Success Metrics (Track Daily in Spreadsheet)

| Metric | Target | Measurement |
|--------|--------|-------------|
| **Coaches onboarded** | 3 | Signed up + TestFlight link sent |
| **Players active** | 15+ | ≥1 session in last 7 days |
| **Sessions/player** | 5+ | Total sessions / active players |
| **D7 Retention** | ≥40% | Players with session Day 1 & Day 7 |
| **Cue 👍 Rate** | ≥70% | Helpful votes / total votes |
| **Crash-free rate** | 99.9% | TestFlight crash reports |
| **CSV exports** | 10+ | Coaches sending data |

**Green Light for Week 3 (Pro Overlay):** All targets hit + ≥50 unique sessions logged.

---

## 📋 Copy-Paste Pack (Save as `coach_outreach.txt`)

```
=== COACH OUTREACH MASTER COPY ===

SUBJECT: Free iOS app analyzes shooting form — need 5 players for beta

BODY:
Hey Coach [Name],

I'm building HoopKernel — an iPhone app that uses the camera to analyze basketball shooting/dribbling form and gives real-time cues like "Your right elbow flared 12° — tuck it."

What I need: 5 of your players to test it for 2 weeks (5 min/day during practice).

What they get:
- Free lifetime access when we launch ($19/mo value)
- Personalized form analysis on every shot/drill
- Exportable CSV data you can review

What you do: Send TestFlight link to 5 players. That's it. I handle onboarding.

No cost. No commitment. Just feedback.

Interested? Reply "YES" and I'll send the TestFlight link + 2-min Loom walkthrough.

Thanks,
[Your Name]
HoopKernel founder
[Your Phone Number]

=== FOLLOW-UP (48h) ===
Hey Coach, just floating this to the top — still have 3 beta spots open for your program. Free lifetime access for your players who test. Let me know if you want in.

=== LOOM SCRIPT ===
"Thanks for testing HoopKernel! Here's your 2-minute setup:
1. Install TestFlight, redeem code: [CODE]
2. Open app → Pick drill: Free Throw, Catch-and-Shoot 3, or 2-Ball Dribble
3. Select handedness
4. Prop phone on tripod/bench at 10ft, 45° angle. Tap 'Start Session'
5. Player shoots/dribbles → App speaks cues: 'Your right elbow flared 12° — tuck it'
6. End session → Rate cue: 👍 Helpful or 👎 Not helpful
7. History tab → All sessions saved. Export CSV anytime.
Questions? Text me at [your number]. Thanks!"
```

---

## 🎯 Monday Action: Text 10 Coaches by Noon

1. Open your phone contacts / Twitter DMs / LinkedIn
2. Find 10 coaches matching Tier 1-3 profiles
3. Paste master copy, customize name
4. Send
5. Track in checklist above
6. By 5pm: Should have 2-3 "YES" replies

**Next:** When first coach says YES → Send TestFlight link + Loom → They onboard 5 players → You're live.