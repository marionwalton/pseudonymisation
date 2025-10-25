install.packages("magick")
install.packages("image.libfacedetection", repos = "https://bnosac.github.io/drat")
library(magick)
library(image.libfacedetection)
image <- image_read("images/maxresdefault-40.png")
faces <- image_detect_faces(image)

plot(faces, image, border = "red", lwd = 7, col = "white")

allfaces <- Map(
  x      = faces$detections$x,
  y      = faces$detections$y,
  width  = faces$detections$width,
  height = faces$detections$height,
  f = function(x, y, width, height){
    image_crop(image, geometry_area(x = x, y = y, width = width, height = height))
  })
allfaces <- do.call(c, allfaces)

blur_images <- image_blur(allfaces, 20, 20)

composite <- image
for (i in seq_along(blur_images)) {
  x_off <- faces$detections$x[i]
  y_off <- faces$detections$y[i]
  offset <- paste0("+", x_off, "+", y_off)
  composite <- image_composite(composite, blur_images[i], offset = offset)
}

image_write(composite, path = "composite.jpg", format = "jpg")
