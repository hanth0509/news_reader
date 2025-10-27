Nguyễn Thị Hoài Hà - 22IT073

# News Reader App

##  Goal
Build a **real-time news application** using the [NewsAPI.org](https://newsapi.org/) REST API.  
This project focuses on **working with APIs**, **asynchronous programming**, and **responsive UI** design in Flutter.



## Features
- Fetch and display live news articles  
- Search for news by keyword  
- Open full articles in the browser  
- Pull-to-refresh functionality  
- Pagination for continuous scrolling  
- Light and Dark mode  
- Secure API key using `.env` file  



## Tech Stack
- **Flutter 3+**
- **HTTP package** for REST API
- **flutter_dotenv** for environment variables
- **url_launcher** for opening web links
- **Material Design 3** UI

---

##  Setup Instructions

### Prerequisites
- Flutter SDK (≥ 3.0.0)
- A valid API key from [https://newsapi.org](https://newsapi.org)


### Create `.env` file
At the project root, create a file named `.env`:

```bash
NEWSAPI_KEY=your_api_key_here
````




### Update `pubspec.yaml`

```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^0.13.6
  url_launcher: ^6.1.10
  flutter_dotenv: ^5.0.2

flutter:
  uses-material-design: true
  assets:
    - .env
```

Then run:

```bash
flutter pub get
```

### Run the App

  ```bash
  flutter run
  ```

## Screenshots

    /assets
