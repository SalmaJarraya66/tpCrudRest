package soa.jaxrslabs.booktrainwebservicerest;

import java.util.HashSet;
import java.util.Set;
import javax.ws.rs.ApplicationPath;
import javax.ws.rs.core.Application;

/** Activates JAX-RS in GlassFish: every REST URL starts with /resources. */
@ApplicationPath("resources")
public class ApplicationConfig extends Application {

    @Override
    public Set<Class<?>> getClasses() {
        Set<Class<?>> classes = new HashSet<>();
        // BookTrainResource is not listed: TrainResource returns it (sub-resource locator)
        classes.add(TrainResource.class);
        return classes;
    }
}
