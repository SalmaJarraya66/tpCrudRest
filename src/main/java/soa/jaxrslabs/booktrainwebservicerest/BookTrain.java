package soa.jaxrslabs.booktrainwebservicerest;

import javax.xml.bind.annotation.XmlRootElement;
import javax.xml.bind.annotation.XmlType;

/** A train reservation. JAXB turns it into a <booktrain> XML element. */
@XmlRootElement(name = "booktrain")
@XmlType(propOrder = {"bookNumber", "currentTrain", "numberPlaces"})
public class BookTrain {

    private String bookNumber;
    private Train currentTrain;
    private int numberPlaces;

    public String getBookNumber() {
        return bookNumber;
    }

    public void setBookNumber(String bookNumber) {
        this.bookNumber = bookNumber;
    }

    public Train getCurrentTrain() {
        return currentTrain;
    }

    public void setCurrentTrain(Train currentTrain) {
        this.currentTrain = currentTrain;
    }

    public int getNumberPlaces() {
        return numberPlaces;
    }

    public void setNumberPlaces(int numberPlaces) {
        this.numberPlaces = numberPlaces;
    }
}
