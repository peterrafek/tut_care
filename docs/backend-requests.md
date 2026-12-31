# What the app needs from the backend

31 December 2026. For the backend team, from the Flutter app (client side).

The most urgent request comes first. Endpoints marked *suggested* are only a
proposal: use the names and shapes that suit you, and tell us.

| # | Topic | What it blocks | Today |
|---|---|---|---|
| 1 | Account deletion | Publishing in either store | No endpoint for the user |
| 2 | Terms and consent | Release: sign-up shows terms and records consent | Placeholder text; consent recorded only at sign-in |
| 3 | Subscriptions and usage | Selling any plan | API has one plan (Pro) and no store purchases |
| 4 | AI session for Ask | Live Assist (off in release builds) | Endpoint exists; the details to connect are missing |
| 5 | Screen sharing | Share Screen (off in release builds) | Needs 4 first, plus a screen mode |

If the first release goes out without paid plans, 3 can come after it. Topics 4
and 5 don't stop a release, because their screens are switched off there.

**Needed for all five: a test server, or test accounts.** We only have the
production server, so we have not called any endpoint that writes data. Points
below that depend on one are read from the API file, not tested.

## 1. Account deletion

Both stores require an app with accounts to let people delete them.
[Google Play](https://support.google.com/googleplay/android-developer/answer/13327111?hl=en)
asks for a way inside the app **and** a web page; deactivating an account does
not count. [Apple](https://developer.apple.com/news/?id=12m75xbj) asks for a
way inside the app. Clause 16.4 of our terms promises it too.

Today only an admin can delete a user (`DELETE /admin/users/{userId}`).

**Please add**

- [ ] An endpoint for signed-in users to delete their own account. *Suggested:*
      `DELETE /users/me`, confirmed with a new OTP code.
- [ ] On success: end all sessions, remove the push token, and delete the
      profile, photo, proof documents, AI documents and messages.
- [ ] A public web page where someone can ask for deletion without the app.
- [ ] Clear error codes, for example when a booking is in progress.

**Please answer**

1. What happens to an open request, a booked trip or an unpaid amount?
2. Is deletion immediate, or after a waiting period? Can it be undone?
3. Which data must be kept, and for how long? The Privacy Policy has to say so.
4. Can the same phone number sign up again?

Deleting an account does not stop a store subscription. The app will tell people
to cancel it in the store, so we need to know whether one is active (topic 3).

## 2. Terms and consent

The app shows the approved terms, version 1.0, in English and Arabic. A
signed-in user can accept them from Profile. That consent is saved on the phone
only and is lost on log out, but clause 2.4 promises that we keep a record.

**Please add**

- [ ] An endpoint to record consent for a signed-in user, with the time taken
      from the server. *Suggested:* `POST /users/me/terms-consent` with
      `{ "termsVersion": "..." }`, returning the version and the time. Sending
      the same version again should keep the first date.
- [ ] `termsVersion` and `termsAcceptedAt` in `GET /users/me`. The API file
      lists only the version there.
- [ ] A history of every consent, not only the last one.
- [ ] The approved text in `/config/terms`. It returns a placeholder in English
      and Arabic. The app has both texts in `assets/legal/`.
- [ ] A way to say that a new version needs consent again (clause 19.2), for
      example the minimum accepted version in `/config`.

**Please answer**

1. Which version name do we use? The server says `1.0.0` and the text says 1.0.
   We suggest `1.0.0` as the id everywhere, with "Version 1.0" as the text.
2. At sign-in, `termsVersion` is sent with the OTP request. Is consent saved at
   that moment, or only after the code is verified? We suggest after.
3. Clause 19.1 promises notice of changes by email, but accounts have no email
   address. Will you add one? If not, the clause has to change.

The checkbox also covers the Privacy Policy, so its version should be recorded
the same way once its text is ready.

## 3. Subscriptions and usage

Plans are sold through Google Play first and Apple later. The app unlocks a plan
only after the backend has verified the purchase. There is no endpoint for that,
so a release build cannot unlock anything.

**What differs from the API file**

| API file | What the app sells |
|---|---|
| Plans `free` and `pro` | Free, Basic, Plus, Pro |
| Pro costs 80 EGP for one month, no renewal | Weekly, monthly and yearly, renewed by the store |
| Paid with `POST /subscriptions` (Fawry, cash...) | Paid only through the store |
| One free daily AI limit; Pro has no limit | Limits for every plan, below |
| `GET /subscriptions/plans` lists no sign-in error | The live server answers 401 without a token |

**Plans**

| | Free | Basic | Plus | Pro |
|---|---|---|---|---|
| Weekly, EGP | - | 29 | 55 | - |
| Monthly, EGP | 0 | 109 | 229 | 399 |
| Yearly, EGP | - | 1,090 | 2,290 | 3,990 |
| Image descriptions a day | 3 | 4 | 8 | 12 |
| Image descriptions a month | 30 | 120 | 240 | 360 |
| Words in a description, up to | 20 | 40 | 40 | 40 |
| Speech minutes a month (Live Camera and Screen Share) | - | 15 | 40 | 90 |
| Voice commands a day | 10 | 20 | 30 | 50 |

**Rules**

- Daily limits restart at 12:00 AM Cairo time, monthly limits on the renewal
  day. Unused amounts do not carry over.
- A speech minute is time the AI actually speaks, not time the camera is open.
  The camera and Screen Share use the same balance.
- **Trial:** new users get Basic limits for three days without a payment, then
  move to Free if they have not subscribed.
- **Upgrade:** starts now, and what was already used this period still counts.
- **Downgrade:** starts at the next renewal.

**Please add**

- [ ] **Verify a purchase.** The app sends the product id and the purchase token.
      Check it with
      [Google](https://developer.android.com/google/play/billing/security) and
      return the plan, period, price, renewal date, whether it renews, and the
      plan that takes over next, if any.
  - The same token again from the same user returns the same result. The app
    repeats the call after a lost connection or a restore.
  - A token that belongs to another account is refused.
  - The app confirms the purchase to Google after your answer. If you do that on
    the server instead, tell us. Unconfirmed purchases are
    [refunded after three days](https://developer.android.com/google/play/billing/integrate).
- [ ] **Follow changes from Google**
      ([real-time notifications](https://developer.android.com/google/play/billing/rtdn-reference)):
      renewal, cancellation, failed payment, refund, upgrade, and a payment that
      was pending. A refund ends the paid features (clause 9.5).
- [ ] **My subscription**, read at sign-in: the fields above for all four plans,
      plus the trial's end date.
- [ ] **Count and enforce limits on the server.**
- [ ] **A "limit reached" error** that says which limit (images today, images
      this month, speech this month, commands today) and when it restarts. The
      current `AI_LIMIT_REACHED` carries neither.

**Can wait**, because the app has no screen for them today

- [ ] **Usage:** images left today and this month, speech minutes left, voice
      commands left today, and the renewal date.
- [ ] **Top-ups**, for paid plans only: 50 images (35 EGP), 100 images (65), 15
      speech minutes (29), 45 speech minutes (79). They are used after the plan's
      own limit runs out, and are valid for three months.

**Please answer**

1. "Monthly limits restart on the renewal day" is clear for monthly plans only.
   What do you suggest for weekly and yearly plans, and for Free? A weekly plan
   should not get a full month's limit every week.
2. When exactly does the trial start, and how do you stop a second one for the
   same person?
3. Clause 9.2 allows one full refund in 12 months. Who checks and records it?

**Not ready on our side:** the store product ids and the app's final package
name. We will send both. You will also need access to the Google Play developer
API.

## 4. AI session for Ask

In Live Assist the user will ask questions about what the camera sees. The app
never opens the microphone until this works. `POST /ai/sessions` returns a
temporary token and a `wsUrl` for a direct connection to the AI provider.

**Please answer**

1. **Provider:** OpenAI or Gemini, and which model?
2. **Connection:** how do we use `token` and `wsUrl`? Please send the message
   format and one working example.
3. **Mode:** `live` or `camera` for questions about the camera picture?
4. **Input:** which audio format? Which image size, and how often?
5. **Output:** audio, text or both? Does it speak Egyptian Arabic? How does the
   user interrupt it?
6. **Expiry:** how long does the token last, and how do we renew or reconnect
   during a session?
7. **Privacy:** are audio and images stored, by us or by the provider, where and
   for how long?

**Please add**

- [ ] AI instructions and safety rules kept on the server, not in the app.
- [ ] Time and usage measured on the server. `/ai/sessions/{id}/end` takes
      `durationSeconds` and `tokensUsed` from the app, and plan limits cannot
      depend on that.
- [ ] Automatic end for sessions the app never closed.
- [ ] Clear error codes: limit reached, AI unavailable, session ended.

## 5. Screen sharing

The user shares the phone's screen and the AI describes it. It uses the same
connection as topic 4, so those answers come first.

- [ ] A `screen` mode in `POST /ai/sessions`, which has `live`, `ocr` and
      `camera`; or confirm that we should use `live`.
- [ ] The image size and rate for a screen, where small text must stay readable.
- [ ] Instructions for describing a screen in Egyptian Arabic and English, which
      never read passwords or card numbers aloud.
- [ ] Sessions long enough for someone who is using another app meanwhile,
      including how to renew the token in the background.
- [ ] A written rule on whether screen images are stored. Both stores ask what
      we collect, and a screen can show private messages.
