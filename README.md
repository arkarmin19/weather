# Weather (CSC452)

Flutter weather app. Pick a city in the side drawer to see current weather,
today's high and low, a 3-day forecast (Show more for 7 days), RealFeel,
UV index, air quality, humidity, sunrise and sunset. Settings has °C/°F
and extreme weather alerts on/off. About has terms, privacy and feedback.

Weather data by [Open-Meteo.com](https://open-meteo.com/) (no API key needed).

Saved cities ("My cities" in the drawer) and feedback are stored in TiDB
through our own backend in the `weather_backend` folder. Set it up first
(see its README), then put its Vercel URL in `lib/config.dart`. Without it,
the weather and the preset cities still work.

## Run it

1. Open this folder in Android Studio (or VS Code).
2. `flutter pub get`
3. Start the emulator and press Run (or `flutter run`).

## Where things are

| File | What it does |
|---|---|
| `lib/main.dart` | Starts the app and picks the weather provider |
| `lib/services/weather_provider.dart` | The interface every weather source implements |
| `lib/services/open_meteo_provider.dart` | Open-Meteo: `http.get` + `json.decode` |
| `lib/services/settings_store.dart` | Saves settings with shared_preferences, makes the device id |
| `lib/services/backend_service.dart` | Calls our backend: cities and feedback (`http.get/post/delete`) |
| `lib/services/city_search.dart` | Finds cities by name (Open-Meteo geocoding) |
| `lib/config.dart` | Backend URL |
| `lib/models/` | `Location`, `CurrentWeather`, `DailyForecast`, `AirQuality`, `WeatherReport` |
| `lib/data/locations.dart` | Cities in the drawer dropdown |
| `lib/screens/` | Home, Add city, Settings, About, Feedback |
| `lib/widgets/` | Drawer, current weather card, forecast row, detail tile, alert banner |
| `lib/utils/alerts.dart` | Extreme weather warnings worked out from the forecast |
| `lib/utils/weather_codes.dart` | Weather code to label, icon and colour |

## Adding another weather source

Write a class that `implements WeatherProvider` (for example
`WeatherApiProvider` for WeatherAPI.com) and change the one line in
`lib/main.dart`. The screens don't change.

## Tests

`flutter test` checks the Open-Meteo parsing, the alerts, the Home screen,
adding and deleting cities, and the feedback form, using sample data.

## Testing with the backend on your computer

Run `node index.js` in `weather_backend`, and set `backendUrl` to
`http://10.0.2.2:3000` (that's your computer, seen from the Android
emulator). Android blocks plain `http` by default, so for this local test
add `android:usesCleartextTraffic="true"` to the `<application>` tag in
`android/app/src/main/AndroidManifest.xml`. The Vercel URL is `https`, so it
doesn't need this.

# Weather backend (Node + Express + TiDB)

Stores the app's saved cities and feedback. Same setup as the CSC452
backend lesson.

## Set up

1. In TiDB Cloud, open your cluster in DBeaver and run `schema.sql`.
   It creates two tables: `saved_cities` and `feedback`.
2. `npm install`
3. Copy `.env.example` to `.env` and paste your TiDB connection URL
   (TiDB Connect → Node.js / mysql2).
4. `node index.js`, then open http://localhost:3000 in the browser.
5. Push to GitHub and deploy on Vercel. Add `DATABASE_URL` under
   Environment Variables in Vercel.
6. Put the Vercel URL in the app's `lib/config.dart`.

## API

| Method | Path | Body / query | Does |
|---|---|---|---|
| GET | `/cities?device_id=…` | | A phone's saved cities |
| POST | `/cities` | `{ device_id, name, country, latitude, longitude }` | Save a city, returns it with its `id` |
| DELETE | `/cities` | `{ id, device_id }` | Remove a saved city |
| POST | `/feedback` | `{ device_id, name, rating (1–5), message }` | Save feedback |
| GET | `/feedback` | | Read all feedback (Thunder Client or browser) |

There is no login. The app makes a random `device_id` once and keeps it on
the phone, so each phone only sees its own cities.


