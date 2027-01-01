extends RefCounted
## Adapted from Abdullah AlSahly (2022), Accelerometer Gyro Mobile Phone,
## UCI Machine Learning Repository, dataset 755, CC BY 4.0.
## https://archive.ics.uci.edu/dataset/755/accelerometer+gyro+mobile+phone+dataset
## https://creativecommons.org/licenses/by/4.0/
## Original accelerometer_gyro_mobile_phone_dataset.csv SHA-256
## 058717dc7edae6033c0189e3b11a0a2a86730e1beb25a90c2b06bcd4c85fa357
##
## Extract gyroZ from CSV lines 14818 through 14829 (including the header
## in that count), timestamps 43:28.4 through 43:29.5. Values unchanged.
## These handheld phone readings were collected for an activity study.
## Only this axis drives game aim. No participant aimed at this target.
## Study and MATLAB Mobile angular velocity convention (radians per second)
## https://doi.org/10.3390/s22176513
## https://www.mathworks.com/help/matlabmobile/ug/sensor-data-collection-with-matlab-mobile.html
const HZ := 10
const Z := [
	-0.299119, -0.195619, -0.060804, -0.495427, -0.315787, -0.080574,
	-0.194487, -0.080433, 0.052148, 0.123129, 0.037052, -0.062794,
]
