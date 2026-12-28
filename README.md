# PeerHour

Students find and reserve study slots offered by more experienced students.
CSCI 410 Project 2: Flutter app, PHP API, online MySQL database.

| Folder | What is in it |
| --- | --- |
| `database/` | `schema.sql` creates the tables, subjects and rooms. `demo_data.sql` is optional sample data. |
| `api/` | The PHP pages that go online. |
| `mobile/` | The Flutter app. |

## 1. Put the database online

1. Create a MySQL database at your host. On Wasmer: open your app, **Databases**, **Add database**.
2. Open the host's database tool and run `database/schema.sql`.
3. Optional: run `database/demo_data.sql` for sample tutors, slots and past sessions, so the charts are not empty. Its header has the sample login.

## 2. Put the API online

1. Deploy the contents of the `api` folder, the same way as in class. On Wasmer you can run `wasmer deploy` inside `api`.
2. Set these environment variables (secrets) at the host:

| Name | Value |
| --- | --- |
| `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USERNAME`, `DB_PASSWORD` | From your database. Wasmer fills these in for you. |
| `MAIL_FROM` | The address that sends the verification codes |
| `BREVO_API_KEY` | A free API key from brevo.com, after you confirm `MAIL_FROM` there as a sender |
| `APP_TIMEZONE` | Optional. The default is `Asia/Beirut`. |

   To send with Gmail instead of Brevo, leave out `BREVO_API_KEY` and set `SMTP_USER` (your Gmail address) and `SMTP_PASS` (a Google *app password*, not your normal one).

   If the host has no environment variables, copy `api/includes/config.example.php` to `config.local.php` and fill it in. Git ignores that copy.
3. Open the API address in a browser. It must show `"ok":true` and `"database":"connected"`.

The host has to allow requests from apps. The free plan of InfinityFree does not: it answers apps with a browser check instead of JSON.

## 3. Run the app on a phone

1. Put your API address in `mobile/lib/api.dart`, in `baseURL`.
2. In a terminal inside `mobile`, run the setup once: `setup.bat` on Windows, `sh setup.sh` on macOS or Linux. It runs `flutter create` for the missing Android files and keeps the files that are already there.
3. Connect the phone with USB debugging on, then run `flutter run --release`.

Needs Flutter 3.35 or newer.

## 4. Make yourself admin

Create an account in the app, then run this in the database tool and log in again:

```sql
UPDATE users SET role = 'admin' WHERE email = 'you@example.com';
```

## Showing the 1-hour reminder

Add a slot that starts about 63 minutes from now, reserve it with another account and lock the phone. The reminder appears about 3 minutes later. A session that starts in less than an hour gets no reminder; **My sessions** shows how soon it starts instead.

## Where each rule is

| Rule | File |
| --- | --- |
| Tutor slots cannot overlap | `teaches_during()` in `api/includes/rules.php`, used by `save_slot.php` |
| Student reservations cannot overlap | `attends_during()` in `rules.php`, used by `reserve.php` |
| A room is used by one slot at a time | `room_taken()` in `rules.php`, used by `save_slot.php` |
| Reservations never exceed the room capacity | `booked_count()` in `rules.php`, used by `reserve.php` |
| Two people cannot take the last seat together | The row locks (`FOR UPDATE`) in `reserve.php` |
| Search shows only slots that can be reserved | `search_slots.php` |
| A reserved slot cannot be changed or removed | `save_slot.php`, `remove_slot.php` |
| CAPTCHA on login and registration | `includes/captcha.php`, `mobile/lib/captcha.dart` |
| The email must exist before an account is made | `send_code.php`, `verify_code.php`, `register.php` |
| Login lasts 24 hours or until logout | `start_session()` in `includes/bootstrap.php`, `logout.php` |
| Reminder 1 hour before | `reminders.php`, `mobile/lib/reminders.dart` |
| Admin charts | `admin_stats.php`, `mobile/lib/admin_charts.dart` |

## Course topics in the app

| Topic | Where to see it |
| --- | --- |
| Stateless and Stateful widgets, `setState` | Every page. `my_slots.dart` is a good example. |
| Custom widgets and callback functions | `MyTextField`, `MyButton` and `RadioGroupWidget` in `widgets.dart` |
| `DropdownMenu`, `Radio`, `Checkbox` | `find_slots.dart`, `widgets.dart`, `tutor_profile.dart` |
| `Navigator`, sending data to a page with its constructor | `find_slots.dart` opens `slot_details.dart` |
| `TextEditingController`, `dispose`, forms with validators | `login.dart`, `register.dart` |
| `showDatePicker`, `showTimePicker` | `slot_form.dart` |
| JSON arrays into a list of objects, `update` callback | `getMySlots()` in `slot.dart` |
| `ListView.builder`, progress circle while loading | `my_slots.dart` |
| `http.post` with a JSON object | `sendRequest()` in `api.dart` |
| `EncryptedSharedPreferences`, logout | `api.dart`, `logout()` in `user.dart` |

## Choices the specification leaves open

- A tutor is a student who also registered to help, so one account can do both and switch panel with the button at the top.
- A slot takes as many students as its room has seats.
- A slot must be at least 30 minutes long and end on the same day.
- Subjects and rooms are added in the database.
- The phone plans reminders when the app is open. If a student books while the tutor's app is closed, the tutor is still reminded, but the text shows the number of students from the last time the app was open.
