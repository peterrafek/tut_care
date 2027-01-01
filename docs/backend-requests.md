# What the app needs from the backend

1 January 2027. For the backend team, from the Flutter app (client side).

The most urgent request comes first. Endpoints marked *suggested* are only a
proposal: use the names and shapes that suit you, and tell us.

| # | Topic | What it blocks | Today |
|---|---|---|---|
| 1 | **Account deletion** | **The release, in either store** | No endpoint for the user |
| 2 | Terms and consent | Release: sign-up shows terms and records consent | Placeholder text; consent recorded only at sign-in |
| 3 | Subscriptions and usage | Selling any plan | API has one plan (Pro) and no store purchases |
| 4 | AI session for Ask | Live Assist (off in release builds) | Endpoint exists; the details to connect are missing |
| 5 | Screen sharing | Share Screen (off in release builds) | Needs 4 first, plus a screen mode |
| 6 | Requests, offers and bookings | Request a Person and Bookings (off in release builds) | Most endpoints exist; some of what the screens show is missing |
| 7 | Payments | Paying for a booking (off in release builds) | The payment step of each method isn't described |
| 8 | Profile, support and Smart Scan | Parts of finished screens | A few fields and endpoints are missing |

If the first release goes out without paid plans, 3 can come after it. Topics 4
to 7 don't stop a release, because their screens are switched off there. Without
6, though, the main button on Home only says "Not available in this app yet".

**Needed for every topic: a test server, or test accounts.** We only have the
production server, so we have not called any endpoint that writes data. Points
below that depend on one are read from the API file, not tested.

## 1. Account deletion (blocks the release)

Both stores require an app with accounts to let people delete them.
[Google Play](https://support.google.com/googleplay/android-developer/answer/13327111?hl=en)
asks for a way inside the app **and** a web page; deactivating an account does
not count. [Apple](https://developer.apple.com/news/?id=12m75xbj) asks for a
way inside the app. Clause 16.4 of our terms promises it too.

Today only an admin can delete a user (`DELETE /admin/users/{userId}`), and the
app must not call that. The app's screens are ready. Until the endpoint exists,
"Delete my account" in a release build always shows an error, sends nothing, and
never says that the account is deleted.

**Please add: the endpoint, confirmed with an OTP**

- [ ] A way for signed-in users to delete their own account. It takes the user
      from the token, never from an id in the request. *Suggested:*
  1. `POST /users/me/deletion/otp` sends a code to the account's own phone
     number and returns `expiresIn` and `resendAfter`, like
     `/auth/otp/request`.
  2. `DELETE /users/me` with `{ "code": "..." }` deletes the account. The code
     works only for deletion, and a sign-in code does not work here.
- [ ] Success means that the account is deleted, or that its deletion can no
      longer fail. The app then signs out and says "Your account is deleted".
- [ ] The same request again, after a lost connection, does not become a
      confusing error: the app must be able to tell "already deleted" from
      "not deleted".
- [ ] Clear error codes: wrong code, expired code, too many tries, and anything
      that prevents deletion, such as a trip in progress.
- [ ] On success, end all sessions on every device and remove the push token.
- [ ] A public web page where someone can ask for deletion without the app.

The app has no screen for the code yet. We will add it once you confirm the
steps.

**Please confirm: what is deleted, what is kept, and for how long**

The app tells people that their profile, photos, documents and voice recordings
are deleted, and that some data may be kept for the periods in the Privacy
Policy. That has to be true. Please fill in the last column.

| Data | What the app says | Kept for how long, and why |
|---|---|---|
| Name, phone number, area, profile photo | Deleted | |
| Services card and other proof documents | Deleted | |
| Pictures, documents and voice recordings used with the AI | Deleted | |
| Messages, suggestions and complaints | Not mentioned | |
| Requests, trips and ratings, which the assistant also has | Not mentioned | |
| Payments and invoices | Not mentioned | |
| Record of consent to the terms (topic 2) | Not mentioned | |
| Server logs and backups | Not mentioned | |

1. Is deletion immediate, or after a waiting period? Can it be undone?
2. Is what you keep separated from the person's name and phone number?
3. Do the AI provider and other companies we use delete their copies too?
4. Can the same phone number sign up again, and does it start empty?
5. What happens to an open request, a booked trip or an unpaid amount?

**Please confirm: an active subscription**

Deleting an account does not cancel a store subscription. Only the user can
cancel it, in Google Play or the App Store. The app says so before deletion and
opens the store's page.

- [ ] Tell the app whether a subscription is active (topic 3). Until then a
      release build shows this warning to everyone.
- [ ] Deletion must not wait for the cancellation: the user may delete the
      account anyway.
- [ ] After deletion, keep accepting the store's notifications for that purchase
      (renewal, cancellation, refund) without recreating the account.
- [ ] Decide what happens when the store keeps charging a deleted account. We
      suggest cancelling the subscription from the server where the store allows
      it, and keeping only what a refund needs. Clause 9.2 allows a refund within
      30 days of a payment.
- [ ] Say whether someone who signs up again can restore a subscription that is
      still paid for.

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

## 6. Requests, offers and bookings

The screens are finished and run on sample data. Connecting them is our work,
and we can start as soon as there is a test server. These points are open.

**Please add**

- [ ] The assistant's name and photo in each offer, in the assistant's profile
      and in `GET /requests/mine`. Each screen shows them.
- [ ] Distance from the user, in each offer.
- [ ] Years of experience, languages, skills and "has a car", in the profile.
- [ ] A way for the user to answer an offer with another price. Today only the
      assistant can make a counteroffer.
- [ ] A text for the meeting point, and the time until arrival while the
      assistant is on the way.
- [ ] Blocking an assistant (*suggested:* `POST /users/me/blocks`).

**Please answer**

1. Is `{assistantId}` the profile's `_id` or the `userId`?
2. `POST /requests` needs a `title`, and the screen has one text field. May we
   send the start of that text?
3. It also needs a `paymentMethod`, which the user only chooses at the end. Is
   `cash` a valid default, and can it be changed later?
4. `POST /requests/{id}/cancel` needs a `reason`, and the screens don't ask for
   one. Can it be optional?
5. The report screen offers "Didn't show up", "Asked for more money", "Made me
   feel unsafe" and "Something else". How do they map to `non_payment`, `misconduct`,
   `no_show` and `other`? Can `description` be optional?
6. Which Socket.io events exist for new offers, messages and the assistant's
   position, and how does the app sign in to them?
7. Are To pickup, In trip and the trip map part of this product? The API has no
   vehicle, plate, route or destination.

## 7. Payments

The app never asks the server for, sends or stores a card number, and it only
says "paid" when the server does.

1. `GET /config` lists only cash. Will Visa, InstaPay and Fawry be added?
2. What does `POST /payments/initiate` return for each method? We expect a page
   of the payment provider for Visa, a code and its expiry for Fawry, and the
   account details for InstaPay.
3. Will people have saved cards? If so, please send only a name and the last
   four digits, with a way to remove one.
4. Is there a receipt we can show or download?

## 8. Profile, support and Smart Scan

- [ ] `avatarUrl` in `PATCH /users/me`. `POST /uploads/signature` has an
      `avatar` purpose, but the link can't be saved afterwards. Until then the
      photo stays on the phone.
- [ ] The home area, in `GET` and `PATCH /users/me`.
- [ ] A way to change the phone number, with a code sent to the new one.
- [ ] Suggestions from Help & support (*suggested:* `POST /suggestions`).
- [ ] The support phone number, for example in `GET /config`.
- [ ] Sign-in by email, or confirm that we should remove "Use email instead".

For Smart Scan: which `type` should `POST /ai/document-jobs` get for a photo, a
PDF, Word, Excel and PowerPoint?
