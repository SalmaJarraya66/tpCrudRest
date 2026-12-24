package soa.jaxrslabs.booktrainwebservicerest;

import java.util.ArrayList;
import java.util.List;
import javax.xml.bind.annotation.XmlElement;
import javax.xml.bind.annotation.XmlRootElement;

/**
 * XML wrapper for a list: <booktrains><booktrain>...</booktrain></booktrains>.
 * JAXB cannot write a plain ArrayList because it has no root element.
 */
@XmlRootElement(name = "booktrains")
public class BookTrains {

    private List<BookTrain> bookTrains = new ArrayList<>();

    /** JAXB needs an empty constructor. */
    public BookTrains() {
    }

    public BookTrains(List<BookTrain> bookTrains) {
        this.bookTrains = bookTrains;
    }

    @XmlElement(name = "booktrain")
    public List<BookTrain> getBookTrains() {
        return bookTrains;
    }

    public void setBookTrains(List<BookTrain> bookTrains) {
        this.bookTrains = bookTrains;
    }
}
