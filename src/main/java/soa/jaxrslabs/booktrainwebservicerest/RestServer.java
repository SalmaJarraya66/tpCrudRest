package soa.jaxrslabs.booktrainwebservicerest;

import java.net.URI;
import org.glassfish.grizzly.http.server.HttpServer;
import org.glassfish.jersey.grizzly2.httpserver.GrizzlyHttpServerFactory;
import org.glassfish.jersey.server.ResourceConfig;

/** Starts the REST service on an embedded Grizzly server (no GlassFish install needed). */
public class RestServer {

    public static final String BASE_URI =
            "http://localhost:8080/BookTrainWebServiceRest/resources/";

    public static void main(String[] args) throws Exception {
        // BookTrainResource is not registered: TrainResource returns it (sub-resource locator).
        // XML support is found automatically from jersey-media-jaxb.
        ResourceConfig config = new ResourceConfig(TrainResource.class);

        HttpServer server = GrizzlyHttpServerFactory.createHttpServer(URI.create(BASE_URI), config);
        Runtime.getRuntime().addShutdownHook(new Thread(server::shutdownNow));

        System.out.println("BOOKTRAIN REST API IS RUNNING");
        System.out.println(BASE_URI + "trains");
        System.out.println("Press Ctrl+C to stop.");

        Thread.currentThread().join();
    }
}
