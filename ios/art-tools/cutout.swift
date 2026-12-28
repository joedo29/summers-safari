// Cuts the animal out of a picture, for the games that move animals around.
// swift cutout.swift in.png out.png   (then save it as webp, 420 pixels high, in Cutouts)
import Vision
import CoreImage
let a = CommandLine.arguments, image = CIImage(contentsOf: URL(fileURLWithPath: a[1]))!
let request = VNGenerateForegroundInstanceMaskRequest(), handler = VNImageRequestHandler(ciImage: image)
try handler.perform([request])
let found = request.results!.first!
let cut = CIImage(cvPixelBuffer: try found.generateMaskedImage(ofInstances: found.allInstances, from: handler, croppedToInstancesExtent: true))
try CIContext().writePNGRepresentation(of: cut, to: URL(fileURLWithPath: a[2]), format: .RGBA8, colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!)
