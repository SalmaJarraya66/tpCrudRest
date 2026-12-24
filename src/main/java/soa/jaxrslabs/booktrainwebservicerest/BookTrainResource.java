package soa.jaxrslabs.booktrainwebservicerest;

import java.util.List;
import javax.ws.rs.Consumes;
import javax.ws.rs.DELETE;
import javax.ws.rs.FormParam;
import javax.ws.rs.GET;
import javax.ws.rs.POST;
import javax.ws.rs.PUT;
import javax.ws.rs.Path;
import javax.ws.rs.PathParam;
import javax.ws.rs.Produces;
import javax.ws.rs.core.MediaType;
import javax.ws.rs.core.Response;
import javax.ws.rs.core.Response.Status;

/** Reached through TrainResource.getBookTrainResource(), so it has no root @Path. */
@Produces("application/xml")
public class BookTrainResource {

    // POST /trains/booktrains   form fields: numTrain, numberPlaces
    // Returns the new reservation number, as in the TP. It is plain text, not an XML document.
    @POST
    @Consumes(MediaType.APPLICATION_FORM_URLENCODED)
    @Produces(MediaType.TEXT_PLAIN)
    public Response createBookTrain(@FormParam("numTrain") String numTrain,
                                    @FormParam("numberPlaces") int numberPlaces) {
        System.out.println("createBookTrain");

        if (numberPlaces < 1) {
            return Response.status(Status.BAD_REQUEST).build();
        }

        Train currentTrain = null;
        for (Train current : BookTrainBD.getTrains()) {
            if (current.getNumTrain().equals(numTrain)) {
                currentTrain = current;
            }
        }
        if (currentTrain == null) {
            return Response
                    .status(Status.NO_CONTENT)
                    .build();
        }

        BookTrain newBookTrain = new BookTrain();
        newBookTrain.setNumberPlaces(numberPlaces);
        newBookTrain.setCurrentTrain(currentTrain);
        newBookTrain.setBookNumber(Long.toString(System.currentTimeMillis()));
        BookTrainBD.getBookTrains().add(newBookTrain);

        return Response
                .status(Status.OK)
                .entity(newBookTrain.getBookNumber())
                .build();
    }

    // GET /trains/booktrains
    @GET
    public Response getBookTrains() {
        System.out.println("getBookTrains");

        return Response
                .status(Status.OK)
                .entity(new BookTrains(BookTrainBD.getBookTrains()))
                .build();
    }

    // GET /trains/booktrains/{id}
    @GET
    @Path("{id}")
    public Response getBookTrain(@PathParam("id") String bookNumber) {
        System.out.println("getBookTrain");

        BookTrain current = findBookTrain(bookNumber);
        if (current == null) {
            return Response.status(Status.NO_CONTENT).build();
        }
        return Response
                .status(Status.OK)
                .entity(current)
                .build();
    }

    // PUT /trains/booktrains/{id}   form field: numberPlaces
    // Not one of the four methods detailed in the TP: added because its
    // introduction says a reservation can also be modified.
    @PUT
    @Path("{id}")
    @Consumes(MediaType.APPLICATION_FORM_URLENCODED)
    public Response updateBookTrain(@PathParam("id") String bookNumber,
                                    @FormParam("numberPlaces") int numberPlaces) {
        System.out.println("updateBookTrain");

        if (numberPlaces < 1) {
            return Response.status(Status.BAD_REQUEST).build();
        }
        BookTrain current = findBookTrain(bookNumber);
        if (current == null) {
            return Response.status(Status.NO_CONTENT).build();
        }
        current.setNumberPlaces(numberPlaces);
        return Response
                .status(Status.OK)
                .entity(current)
                .build();
    }

    // DELETE /trains/booktrains/{id}
    @DELETE
    @Path("{id}")
    public Response removeBookTrain(@PathParam("id") String bookNumber) {
        System.out.println("removeBookTrain");

        BookTrain currentBookTrain = findBookTrain(bookNumber);
        if (currentBookTrain == null) {
            return Response.status(Status.NO_CONTENT).build();
        }
        BookTrainBD.getBookTrains().remove(currentBookTrain);
        return Response.status(Status.ACCEPTED).build();
    }

    private static BookTrain findBookTrain(String bookNumber) {
        List<BookTrain> bookTrains = BookTrainBD.getBookTrains();
        for (BookTrain current : bookTrains) {
            if (current.getBookNumber().equals(bookNumber)) {
                return current;
            }
        }
        return null;
    }
}
