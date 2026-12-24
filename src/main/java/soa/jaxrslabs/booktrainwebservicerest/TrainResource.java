package soa.jaxrslabs.booktrainwebservicerest;

import java.util.ArrayList;
import java.util.List;
import javax.ws.rs.GET;
import javax.ws.rs.Path;
import javax.ws.rs.PathParam;
import javax.ws.rs.Produces;
import javax.ws.rs.QueryParam;
import javax.ws.rs.core.Response;
import javax.ws.rs.core.Response.Status;

@Path("/trains")
@Produces("application/xml")
public class TrainResource {

    public TrainResource() {
    }

    // GET /trains
    @GET
    public Response getTrains() {
        System.out.println("getTrains");

        return Response
                .status(Status.OK)
                .entity(new Trains(BookTrainBD.getTrains()))
                .build();
    }

    // GET /trains/numTrain-TR123
    @GET
    @Path("numTrain-{id}")
    public Response getTrain(@PathParam("id") String numTrain) {
        System.out.println("getTrain");

        for (Train current : BookTrainBD.getTrains()) {
            if (numTrain.equals(current.getNumTrain())) {
                return Response
                        .status(Status.OK)
                        .entity(current)
                        .build();
            }
        }
        return Response
                .status(Status.NO_CONTENT)
                .build();
    }

    // GET /trains/search?departure=poitiers&arrival=paris&arrivalhour=1250
    // "arrivalhour" is the name used in the TP; it is compared with heureDepart.
    // A criterion that is missing from the URL is ignored.
    @GET
    @Path("/search")
    public Response searchTrainsByCriteria(@QueryParam("departure") String departure,
                                           @QueryParam("arrival") String arrival,
                                           @QueryParam("arrivalhour") String arrivalHour) {
        System.out.println("searchTrainsByCriteria");

        Integer hour = null;
        if (arrivalHour != null && !arrivalHour.isEmpty()) {
            try {
                hour = Integer.valueOf(arrivalHour);
            } catch (NumberFormatException e) {
                return Response.status(Status.BAD_REQUEST).build();
            }
        }

        List<Train> result = new ArrayList<Train>();
        for (Train current : BookTrainBD.getTrains()) {
            if (matches(departure, current.getVilleDepart())
                    && matches(arrival, current.getVilleArrivee())
                    && (hour == null || hour == current.getHeureDepart())) {
                result.add(current);
            }
        }

        return Response
                .status(Status.OK)
                .entity(new Trains(result))
                .build();
    }

    private static boolean matches(String criterion, String city) {
        return criterion == null || criterion.isEmpty() || criterion.equalsIgnoreCase(city);
    }

    // Sub-resource locator: every /trains/booktrains URL is handled by BookTrainResource
    @Path("/booktrains")
    public BookTrainResource getBookTrainResource() {
        return new BookTrainResource();
    }
}
