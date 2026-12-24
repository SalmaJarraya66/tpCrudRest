# TP2 - BookTrainWebServiceRest (GlassFish)

CRUD REST service for trains and reservations: Java EE 8, JAX-RS (`javax.ws.rs`), JAXB, Maven, GlassFish 5.1.

## Requirements

- GlassFish 5.1 with a JDK 8
- JDK 17 and Maven to build (`deploy.ps1` finds both)

## Build and deploy

    .\deploy.cmd

The script looks for GlassFish in the Downloads folder. To choose another copy:

    .\deploy.cmd -GlassFish "C:\path\to\glassfish5"

Stop GlassFish with `.\deploy.cmd -Stop`.

By hand:

    mvn clean package
    asadmin start-domain domain1
    asadmin deploy --force=true --contextroot BookTrainWebServiceRest target\BookTrainWebServiceRest.war

## Test

Run `.\test.cmd` once the service is deployed, or import `TP2_BookTrain.postman_collection.json` in Postman.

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
Reservations are kept in memory and disappear when the server stops or the application is redeployed.

## Demo commands (PowerShell)

    $u = "http://localhost:8080/BookTrainWebServiceRest/resources/trains/booktrains"
    $id = Invoke-RestMethod -Method Post -Uri $u -Body @{ numTrain = "TR127"; numberPlaces = 2 }
    (Invoke-WebRequest -UseBasicParsing "$u/$id").Content
    Invoke-RestMethod -Method Put -Uri "$u/$id" -ContentType "application/x-www-form-urlencoded" -Body @{ numberPlaces = 5 }
    (Invoke-WebRequest -UseBasicParsing $u).Content
    Invoke-RestMethod -Method Delete -Uri "$u/$id"

`$u` can also be opened in a browser to see the list of reservations.
