A server app built using [Shelf](https://pub.dev/packages/shelf),
configured to enable running with [Docker](https://www.docker.com/).

This sample code handles HTTP GET requests to `/` and `/echo/<message>`

# Running the sample

## Running with the Dart SDK

You can run the example with the [Dart SDK](https://dart.dev/get-dart)
like this:

```
$ dart run bin/server.dart
Server listening on port 8080
```

And then from a second terminal:
```
$ curl http://0.0.0.0:8080
Hello, World!
$ curl http://0.0.0.0:8080/echo/I_love_Dart
I_love_Dart
```

## Running with Docker

If you have [Docker Desktop](https://www.docker.com/get-started) installed, you
can build and run with the `docker` command:

```
$ docker build . -t myserver
$ docker run -it -p 8080:8080 myserver
Server listening on port 8080
```

And then from a second terminal:
```
$ curl http://0.0.0.0:8080
Hello, World!
$ curl http://0.0.0.0:8080/echo/I_love_Dart
I_love_Dart
```

You should see the logging printed in the first terminal:
```
2021-05-06T15:47:04.620417  0:00:00.000158 GET     [200] /
2021-05-06T15:47:08.392928  0:00:00.001216 GET     [200] /echo/I_love_Dart
```

## Image screening

The default `GUSO_SCREENING_MODE=combined` requires CLIP to accept seaweed
as the main subject. It then compares CLIP target cues with MobileNetV3 Small
from `model_archive/species_mobilenetv3_best.pth`. Include this checkpoint
when deploying. Agreement on guso allows MobileNetV3 Large to grade quality.
A Kappaphycus score of at least 0.95 can resolve an uncertain target check.
If the top species score is below 0.50, both CLIP views must pass the stronger
guso criteria in `_combined_status` to override a competing prediction.
These provisional thresholds do not guarantee correct identification.
A rejected photo gets no grade or draft. A screening model failure returns
HTTP 503. To restore the earlier CLIP-only screening, set
`GUSO_SCREENING_MODE=clip_only` in `backend/.env` and restart FastAPI.

The species score is a screening signal. It does not establish species identity.
The existing confidence field still refers to quality. Uvicorn info logs show
which stages ran, linked by a request ID.

From the backend directory with the virtual environment active, run
`python -m unittest discover -s tests` for regression tests or
`python -m tools.audit_screening` for a comparison using the Guide photos and
`dataset/species/validation`. The comparison requires local model weights and
CLIP assets. It measures screening on those samples only. Evaluating grade
accuracy requires separate photos with known quality grades.
