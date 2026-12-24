package soa.jaxrslabs.booktrainwebservicerest;

import java.util.ArrayList;
import java.util.List;
import javax.xml.bind.annotation.XmlElement;
import javax.xml.bind.annotation.XmlRootElement;

/**
 * XML wrapper for a list: <trains><train>...</train></trains>.
 * JAXB cannot write a plain ArrayList because it has no root element.
 */
@XmlRootElement(name = "trains")
public class Trains {

    private List<Train> trains = new ArrayList<>();

    /** JAXB needs an empty constructor. */
    public Trains() {
    }

    public Trains(List<Train> trains) {
        this.trains = trains;
    }

    @XmlElement(name = "train")
    public List<Train> getTrains() {
        return trains;
    }

    public void setTrains(List<Train> trains) {
        this.trains = trains;
    }
}
