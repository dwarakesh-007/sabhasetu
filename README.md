# SabhaSetu: farm seminars in every farmer's language

**Live demo:** https://sabhasetu.serverpod.space
**API:** https://sabhasetu.api.serverpod.space
**Team SHOURYANGAS** (YUGMORA '26, Enterprise Tech, SDG 12): Cheela Dwarakesh, Kaavya Talakondapally, Bobbili Charanya, D Krishna Mohan

## The problem

Students, agriculture officers and experts visit villages to run seminars on
soil health, water-saving irrigation, safe pesticide use and government
schemes. But farmers in one gathering often speak different languages, and
many cannot read printed handouts. Most of the advice is lost, and the
farming practices that would cut fertiliser, pesticide and water waste never
take hold.

## What SabhaSetu does

The expert talks into a phone. Every farmer opens a link or scans a QR code
and hears the seminar **aloud, live, in their own language**, with captions
too.

| For the expert | For the farmer |
| --- | --- |
| Start a seminar from a farm topic and get a QR code and 4-digit code | Join with the code, a name and a language |
| Mic is on as soon as the seminar starts; each phrase is sent when they pause | Hears every line read aloud in their language, with no tap needed |
| Sees everyone in the room, Discord-style, with a green ring while speaking | Asks a question by voice in their language |
| Reads farmers' questions translated into their own language | Sends reactions (👍 👏 ❓ ...) |
| Live SDG 12 impact card: farmers reached, languages, interpreter-hours and printed pages saved, average quiz score | Takes a 3-question spoken quiz, then downloads notes and a summary in their language |

10 languages: English, Hindi, Telugu, Tamil, Kannada, Malayalam, Marathi,
Bengali, Gujarati and Punjabi.

## SDG 12 impact (measured live in the app)

- **Interpreter-hours saved:** one interpreter per extra language, for the
  length of the seminar.
- **Printed pages saved:** one handout per farmer, about 250 words a page,
  replaced by notes on their phone.
- **Learning measured:** the average quiz score shows how much farmers
  understood, not just that they attended.

## Architecture

```
 Expert's phone (Flutter web)            Farmers' phones (Flutter web)
   mic -> phrase on each pause             captions + read-aloud + quiz
            |                                         ^
            v                                         |
   +---------------- Serverpod 4.2 on Serverpod Cloud ----------------+
   |  RoomEndpoint: rooms, lines, presence, questions, reactions,     |
   |  transcript, summary, quiz  (streams over one WebSocket)         |
   |  Shared caches: one Gnani call per line per language             |
   |  Priority queue: speech-to-text > translation > read-aloud       |
   +------------------+-------------------------+---------------------+
                      |                         |
              PostgreSQL (rooms,         Gnani (api.vachana.ai)
              caption lines)             Prisma STT, Evon LLM
                                         (translate, summary, quiz),
                                         Timbre TTS
```

- `sabhasetu_server`: Serverpod backend (`lib/src/rooms/room_endpoint.dart`,
  `lib/src/gnani/gnani_client.dart`, `lib/src/translate/translator.dart`).
- `sabhasetu_flutter`: the web app (`lib/screens`, `lib/widgets`,
  `lib/voice/mic_chunker.dart` for pause detection).
- `sabhasetu_client`: generated client, plus live test scripts in `tool/`.

## Run it

```bash
# Deploy (builds the Flutter web app first)
cd sabhasetu_server
scloud deploy

# Live checks against the deployed server
cd ../sabhasetu_client
dart run tool/smoke_test.dart https://sabhasetu.api.serverpod.space/
dart run tool/features_test.dart https://sabhasetu.api.serverpod.space/ <room code>
dart run tool/quiz_test.dart https://sabhasetu.api.serverpod.space/
```

The Gnani API key is a Serverpod Cloud password named `gnaniApiKey`.

## Credits

Built during YUGMORA '26 with the help of an AI coding assistant.

Libraries and services used:
- [Serverpod](https://serverpod.dev) 4.2 and Serverpod Cloud (backend,
  database, hosting)
- [Flutter](https://flutter.dev) (web app)
- [Gnani / Vachana API](https://vachana.ai): Prisma speech-to-text, Evon
  language model, Timbre text-to-speech
- Dart packages: `record`, `http`, `web`, `qr_flutter`, `google_fonts`
  (Plus Jakarta Sans), `serverpod_flutter`
