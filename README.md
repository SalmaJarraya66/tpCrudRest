# TP2 - BookTrainWebServiceRest

CRUD REST service for trains and reservations: Java 17, JAX-RS (`javax.ws.rs`), Jersey 2.40, JAXB, Maven.
It runs on an embedded Grizzly server, so GlassFish is not needed.

## Install

- JDK 17
- Maven, on the PATH or in `C:\tools\apache-maven-...` (`start.ps1` finds both)
- Internet access for the first start: Maven downloads the libraries

## Run

In VS Code: **File > Open Folder** and choose the folder that contains `pom.xml`. In the terminal:

    .\start.cmd

Wait for `BOOKTRAIN REST API IS RUNNING`. Stop with Ctrl+C.

By hand, in any new PowerShell window:

    $env:Path += ";C:\tools\apache-maven-3.10.3\bin"
    mvn clean compile exec:java

## Test

With the server running, open a second terminal:

    .\test.cmd

## Endpoints

Base: `http://localhost:8080/BookTrainWebServiceRest/resources`

| Method | Path | Result |
|---|---|---|
| GET | `/trains` | all trains |
| GET | `/trains/numTrain-TR123` | one train |
| GET | `/trains/search?departure=poitiers&arrival=paris&arrivalhour=1250` | matching trains |
| POST | `/trains/booktrains` (form: `numTrain`, `numberPlaces`) | new reservation number, as plain text |
| GET | `/trains/booktrains` | all reservations |
| GET | `/trains/booktrains/{id}` | one reservation |
| PUT | `/trains/booktrains/{id}` (form: `numberPlaces`) | modified reservation |
| DELETE | `/trains/booktrains/{id}` | 202 |

An unknown train or reservation returns 204 (No Content), as in the TP. Invalid values return 400.
Reservations are kept in memory and disappear when the server stops.

## Demo commands (PowerShell)

    $u = "http://localhost:8080/BookTrainWebServiceRest/resources/trains/booktrains"
    $id = Invoke-RestMethod -Method Post -Uri $u -Body @{ numTrain = "TR127"; numberPlaces = 2 }
    (Invoke-WebRequest -UseBasicParsing "$u/$id").Content
    Invoke-RestMethod -Method Put -Uri "$u/$id" -ContentType "application/x-www-form-urlencoded" -Body @{ numberPlaces = 5 }
    (Invoke-WebRequest -UseBasicParsing $u).Content
    Invoke-RestMethod -Method Delete -Uri "$u/$id"

`$u` can also be opened in a browser to see the list of reservations.
