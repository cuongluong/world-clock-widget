# World Clock widget

An iPhone home-screen widget that shows the time in up to 12 cities. Each
city is a small window onto its own sky, with the sun, moon and stars where
they really are right now.

| Size   | Cities                                                       |
| ------ | ------------------------------------------------------------ |
| Small  | 4                                                            |
| Medium | Up to 12, 4 at a time; tap the right edge for the next group |
| Large  | 6                                                            |

Everything here is built on a Mac in the cloud by GitHub Actions, so you only
need a Windows PC, a web browser and your iPhone.

## What's in the project

| Path                                 | What it is                                              |
| ------------------------------------ | ------------------------------------------------------- |
| `App/CitiesView.swift`               | The app screen where you choose and order your cities   |
| `Widget/WorldClockWidget.swift`      | The widget and its timeline                             |
| `Shared/WidgetModel.swift`           | The widget's settings and the next-cities button        |
| `Shared/CityStore.swift`             | Your chosen cities, shared by the app and the widget    |
| `Shared/ClockViews.swift`            | How the cities look                                     |
| `Shared/Cities.swift`                | City search and the cities suggested first              |
| `Shared/CityData.swift`              | Every built-in city, by country and time zone           |
| `Shared/CityCoordinates.swift`       | Where each city is, so the sun sits right in its sky    |
| `App/WorldClockApp.swift`            | The app, and its page on how to add the widget          |
| `project.yml`                        | Project settings; turned into an Xcode project on the build Mac |
| `.github/workflows/build.yml`        | The cloud build                                         |

## Part 1: check it compiles (free, no Apple account)

1. Create a GitHub repository and put these files in it.
2. Open the repository's **Actions** tab. Each push to any
   branch runs **Build**, and the
   **Check it compiles** job turns green when the code builds.

Public repositories get unlimited build minutes. Private ones get 2,000 free
minutes a month, and Mac minutes count 10×, so about 200 Mac minutes. One
build takes roughly 5 to 10 minutes.

## Part 2: get it on your iPhone with TestFlight

This needs a paid **Apple Developer Program** membership ($99/year). Every step
below works in a browser on Windows.

1. **Join the Apple Developer Program** at developer.apple.com/programs.
   Approval can take a day or two.
2. **Find your Team ID**: developer.apple.com/account, under Membership
   details. It's 10 letters and numbers.
3. **Choose your app ID prefix**, such as `com.yourlastname`. It must be unique
   to you. The app becomes `com.yourlastname.worldclock`.
4. **Register the app ID**: developer.apple.com/account → Certificates, IDs &
   Profiles → Identifiers → **+** → App IDs → App. Enter
   `com.yourlastname.worldclock` as an explicit bundle ID.
5. **Create the app in App Store Connect**: appstoreconnect.apple.com → Apps →
   **+** → New App. Pick iOS, name it (for example "World Clock Bands"; names
   must be unique on the App Store), and choose the bundle ID from step 4.
6. **Create an API key**: App Store Connect → Users and Access → Integrations →
   App Store Connect API → **+**. Give it **Admin** access so the build can
   create signing certificates. Download the `.p8` file (you can only
   download it once) and note the **Key ID** and **Issuer ID**.
7. **Add the settings to GitHub**: your repository → Settings → Secrets and
   variables → Actions.

   Under **Secrets**:

   | Name            | Value                                         |
   | --------------- | --------------------------------------------- |
   | `ASC_KEY_ID`    | The Key ID from step 6                        |
   | `ASC_ISSUER_ID` | The Issuer ID from step 6                     |
   | `ASC_KEY_P8`    | The whole text of the `.p8` file (open it in Notepad and copy everything) |
   | `TEAM_ID`       | Your Team ID from step 2                      |

   Under **Variables**:

   | Name            | Value                                         |
   | --------------- | --------------------------------------------- |
   | `APP_ID_PREFIX` | Your prefix from step 3, e.g. `com.yourlastname` (without `.worldclock`) |

8. **Run the upload**: Actions → Build → **Run workflow**, tick **Upload to
   TestFlight**, then **Run workflow**.
9. **Install on your iPhone**: after the upload, Apple processes the build for
   about 10 to 30 minutes. Install the **TestFlight** app from the App Store,
   then in App Store Connect → your app → TestFlight, add yourself as an
   internal tester. Open the invite on your iPhone and tap Install.

TestFlight builds stop working after 90 days. Run step 8 again to get a fresh one.

## Adding the widget

1. Touch and hold an empty spot on the Home Screen until the apps jiggle.
2. Tap **Edit** → **Add Widget**, search for **World Clock**, and pick a size.
3. Open the **World Clock** app to choose your cities and their order. Every
   widget follows that list. Until you change it, a widget keeps the cities set
   on it, or shows New York, Tokyo, London and Singapore.
4. To give one widget its own cities, touch and hold it → **Edit Widget** →
   switch off **Use Cities From the App**.

The app and the widget share your list through an App Group,
`group.<your prefix>.worldclock`. Register it once at
developer.apple.com/account → Identifiers → App Groups, then select it under
App Groups for both app IDs (the app and its `.widget`).

## Changing the design

Each city's sky comes from how high the sun is there right now, worked out
from the city's latitude and longitude, so dawn and dusk follow the real sun
through the seasons.

- Sky colors: `Sky.keyframes` in `Shared/ClockViews.swift` (sun height in
  degrees, then the top and bottom color).
- Sun, moon and stars: `SkyBackdrop`, `SunGlow`, `Moon` and `Stars` in the same file.
- To add a city to the top of the picker, add it to `featuredPairs` in
  `Shared/Cities.swift`. Every other time zone iOS knows is already searchable;
  a city without its own coordinates uses its time zone's main city.

## Credits

City coordinates are from [GeoNames](https://www.geonames.org), licensed under
[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Time zone positions
are from the IANA time zone database, which is in the public domain.
