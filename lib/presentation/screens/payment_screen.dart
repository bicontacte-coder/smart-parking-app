import 'package:flutter/material.dart';
import '../../domain/entities/booking_draft.dart';
import '../../domain/entities/parking.dart';
import 'package:flutter_svg/flutter_svg.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});
  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
//-BookingDraft de test
  BookingDraft bookingDraft = BookingDraft(
    parking: Parking(
      name: 'Parking de la Gare',
      address: 'Boulevard Zerktouni, Oujda',
      latitude: 34.6814,
      longitude: -1.9086,
      price: 5.0,
      availableSpots: 8,
      rating: 3.8,
      image: 'assets/parking-gare.png',
      spots: [],
    ),
    spot: 'B03',
  );
//------Durée de réservation
  int hours = 1;
  int minutes = 0;
//------Sélection du mode de paiement
  bool isPaymentSelected = false;
//------Calcul du prix total
double calculateTotalPrice() {
  return bookingDraft.parking.price * (hours + minutes / 60);
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body:Container(
            decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(-0.45, -0.05),
                  end: Alignment(0.94, 0.05),
                  colors: [
                    Color(0xFF712DF5),
                    Color(0xFF8B13D0),
                  ],
                ),
              ),
            child:Stack(
              children:[
//------------- Header Payment
                Positioned(
                  top: 35,
                  left: 15,
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {},
                        child: Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Payment',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                        ),
                      ),
                    ],
                  ),
                ),
//------------- main Container
                Positioned(
                  top: 73,
                  left: 0,
                  right: 0,
                  bottom: 25,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(35),
                    ),
                    child: Column(
                      children: [
//--------------------- Informations du parking
                        Padding(
                          padding: EdgeInsets.all(15),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: Image.asset(
                                  bookingDraft.parking.image,
                                  width: 170,
                                  height: 97,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  children: [
                                    Text(
                                      bookingDraft.parking.name,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.location_on_outlined,
                                          color: Color(0xFF6200EE),
                                          size: 18,
                                        ),
                                        SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            bookingDraft.parking.address,
                                            style: TextStyle(fontSize: 12),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      '${bookingDraft.parking.price} Dh/h',
                                      style: TextStyle(
                                        color: Color(0xFF7544FF),
                                        fontSize: 20,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
//--------------------- Séparateur
                        Divider(
                          indent: 12,
                          endIndent: 12,
                          color: Colors.black26,
                          thickness: 1,
                        ),
//--------------------- Parking Spot
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                          child: Row(
                            children: [
                              Text(
                                'Parking Spot',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 12),
                              Container(
                                width: 65,
                                height: 49,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: Color(0xFF702BFF),
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: Text(
                                  bookingDraft.spot,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
//--------------------- Parking Duration titre 
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Parking Duration',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 7),
                            SvgPicture.asset(
                              'assets/clock.svg',
                              width: 24,
                              height: 24,
                            ),
                          ],
                        ),
//--------------------- Sélection de la durée
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
//------------------------- Augmenter les heures
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  hours++;
                                });
                              },
                              child: SvgPicture.asset(
                                'assets/plus-circle.svg',
                                width: 24,
                                height: 24,
                              ),
                            ),
                            SizedBox(width: 8),
                            Container(
                              width: 64,
                              height: 39,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '$hours',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            SizedBox(width: 8),
                            Text(
                              'h',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 8),
//------------------------- Diminuer les heures
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  if (hours > 1) hours--;
                                });
                              },
                              child: SvgPicture.asset(
                                'assets/minus-circle.svg',
                                width: 24,
                                height: 24,
                              ),
                            ),
                            SizedBox(width: 25),
//------------------------- Augmenter les minutes
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  minutes += 10;
                                  if (minutes >= 60) {
                                    minutes -= 60;
                                    hours++;
                                  }
                                });
                              },
                              child: SvgPicture.asset(
                                'assets/plus-circle.svg',
                                width: 24,
                                height: 24,
                              ),
                            ),
                            SizedBox(width: 8),
                            Container(
                              width: 64,
                              height: 39,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                minutes.toString().padLeft(2, '0'),
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            SizedBox(width: 8),
                            Text(
                              'm',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 8),
//------------------------- Diminuer les minutes
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  if (hours * 60 + minutes >= 70) {
                                    minutes -= 10;
                                    if (minutes < 0) {
                                      hours--;
                                      minutes += 60;
                                    }
                                  }
                                });
                              },
                              child: SvgPicture.asset(
                                'assets/minus-circle.svg',
                                width: 24,
                                height: 24,
                              ),
                            ),
                          ],
                        ),
//*---------------------------------------------
                        Divider(
                          indent: 12,
                          endIndent: 12,
                          thickness: 1,
                          color: Colors.black.withValues(alpha: 0.25),
                        ),
//--------------------- Payment Method
                      Text(
                        'Payment Method',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 25),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            isPaymentSelected = !isPaymentSelected;
                          });
                        },
                        child: Container(
                          width: 320,
                          height: 70,
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Row(
                            children: [
                              SvgPicture.asset(
                                'assets/credit-card.svg',
                                width: 24,
                                height: 24,
                              ),
                              SizedBox(width: 15),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Credit Card',
                                    style: TextStyle(fontSize: 18),
                                  ),
                                  Text(
                                    'Simulated payment',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                              Spacer(),
                              SvgPicture.asset(
                                isPaymentSelected
                                    ? 'assets/check-circle-selected.svg'
                                    : 'assets/check-circle.svg',
                                width: 24,
                                height: 24,
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 25),
                      Divider(
                        indent: 12,
                        endIndent: 12,
                        thickness: 1,
                        color: Colors.black.withValues(alpha: 0.25),
                      ),
//--------------------- Total Price
                      Text(
                        'Total Price',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '${calculateTotalPrice().toStringAsFixed(2)} Dh',
                        style: TextStyle(
                          fontSize: 32,
                          color: Color(0xFF7544FF),
                        ),
                      ),
//--------------------- Cofirme Button
                      SizedBox(
                        width: 292,
                        height: 84,
                        child: ElevatedButton(
                          onPressed: isPaymentSelected ? () {} : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF4C00FF),
                            disabledBackgroundColor: Colors.grey,
                            foregroundColor: Colors.white,
                            disabledForegroundColor: Colors.white70,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Confirm & Pay',
                                style: TextStyle(fontSize: 24),
                              ),
                              SizedBox(width: 10),
                              SvgPicture.asset(
                                'assets/lock.svg',
                                width: 24,
                                height: 24,
                              ),
                            ],
                          ),
                        ),
                      ),




                        
                      ],
                    ),
                  ),
                ),



              ],
            ),
      ),
    );
  }
}
