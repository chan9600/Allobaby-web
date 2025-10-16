import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BottomSheetTop extends StatelessWidget {
  final String image;
  final String image2;
  final String text1;
  final String text2;
  final String text3;
  final String text4;
  final String text5;
  final String text6;
  final String text7;
  const BottomSheetTop(
      {super.key,
      required this.image,
      required this.text1,
      required this.text2,
      required this.text3,
       this.text4="",
       this.text5="",
      required this.text6,
      required this.text7, required this.image2});

  @override
  Widget build(BuildContext context) {
    final PrimaryColor = Theme.of(context).primaryColor;
    return Column(
      children: [
        SizedBox(
          height:330,
          child: Stack(
            children: [
              Column(
                children: [
                  SizedBox(
                    height: 60,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                     
                      Image.asset(
                        image,
                        scale: 1,
                      ),
                       SizedBox(
                        width: 40,
                      ),
                    ],
                  ),
                ],
              ),
              Positioned(
                top: 40,
                child: Container(
                  margin: EdgeInsets.only(left: 30),
                  padding: EdgeInsets.symmetric(vertical: 15, horizontal: 15),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: PrimaryColor, width: 2),
                      borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                          bottomLeft: Radius.circular(20))),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        text1.tr,
                        style: TextStyle(
                            color: PrimaryColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600),
                      ),
                     Text(
                        text2.tr,
                        style: TextStyle(
                            color: PrimaryColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600),
                      ),
                     text3!=""?  Text(
                        text3.tr,
                        style: TextStyle(
                            color: PrimaryColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600),
                      ):SizedBox(),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 25,
                top: 220,
                child:text4!=""&&text5!=""?Container(
                  padding: EdgeInsets.symmetric(vertical: 15, horizontal: 15),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: PrimaryColor, width: 2),
                      borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20),
                          bottomRight: Radius.circular(20),
                          bottomLeft: Radius.circular(20))),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        text4.tr,
                        style: TextStyle(
                            color: PrimaryColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600),
                      ),
                      Text(
                        text5.tr,
                        style: TextStyle(
                            color: PrimaryColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ):SizedBox()
              )
            ],
          ),
        ),
        // Container(
        //   decoration: BoxDecoration(
        //       color: Colors.white,
        //       border: Border.all(color: PrimaryColor, width: 2),
        //       borderRadius: BorderRadius.only(
        //           topLeft: Radius.circular(20),
        //           topRight: Radius.circular(20),
        //           bottomLeft: Radius.circular(20),
        //           bottomRight: Radius.circular(20))),
        //   padding: EdgeInsets.symmetric(vertical: 15, horizontal: 15),
        //   margin: EdgeInsets.symmetric(horizontal: 20),
        //   child: Row(
        //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //     children: [
        //       Row(
        //         spacing: 10,
        //         children: [
        //           Image.asset(image2),
        //           Column(
        //             crossAxisAlignment: CrossAxisAlignment.start,
        //             children: [
        //               Text(
        //                 text6.tr,
        //                 style: TextStyle(
        //                     color: PrimaryColor,
        //                     fontSize: 17,
        //                     fontWeight: FontWeight.w600),
        //               ),
        //               Text(
        //                 text7,
        //                 style: TextStyle(
        //                     color: PrimaryColor,
        //                     fontSize: 10,
        //                     fontWeight: FontWeight.w600),
        //               ),
        //             ],
        //           ),
        //         ],
        //       ),
        //       Icon(Icons.arrow_forward_ios)
        //     ],
        //   ),
        // ),
       
       
        SizedBox(
          height: 20,
        )
      ],
    );
  }
}
