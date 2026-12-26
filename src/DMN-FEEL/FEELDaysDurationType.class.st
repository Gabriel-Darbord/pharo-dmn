"
I am the type 'days and time duration', of a FEELDaysDuration.

	FEELType daysDuration includes: (FEELDaysDuration days: 1) ""true""
"
Class {
	#name : 'FEELDaysDurationType',
	#superclass : 'FEELDurationType',
	#category : 'DMN-FEEL-Types',
	#package : 'DMN-FEEL',
	#tag : 'Types'
}

{ #category : 'analysis' }
FEELDaysDurationType >> isLine [

	^ true
]

{ #category : 'accessing' }
FEELDaysDurationType >> name [

	^ 'days and time duration'
]

{ #category : 'analysis' }
FEELDaysDurationType >> placeOf: aValue [

	^ aValue nanoseconds
]

{ #category : 'analysis' }
FEELDaysDurationType >> placeStep [
	"A day."

	^ 86400 * 1000000000
]

{ #category : 'accessing' }
FEELDaysDurationType >> properties [

	^ #( 'days' #days 'hours' #hours 'minutes' #minutes 'seconds' #seconds )
]

{ #category : 'analysis' }
FEELDaysDurationType >> valueAt: anInteger like: aValue [

	^ FEELDaysDuration nanoseconds: anInteger
]
