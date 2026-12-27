"
I am the type 'years and months duration', of a FEELMonthsDuration.

	FEELType monthsDuration includes: (FEELMonthsDuration months: 1) ""true""
"
Class {
	#name : 'FEELMonthsDurationType',
	#superclass : 'FEELDurationType',
	#category : 'DMN-FEEL-Types',
	#package : 'DMN-FEEL',
	#tag : 'Types'
}

{ #category : 'analysis' }
FEELMonthsDurationType >> isLine [

	^ true
]

{ #category : 'accessing' }
FEELMonthsDurationType >> name [

	^ 'years and months duration'
]

{ #category : 'analysis' }
FEELMonthsDurationType >> placeOf: aValue [

	^ aValue amount
]

{ #category : 'accessing' }
FEELMonthsDurationType >> properties [

	^ #( 'years' #years 'months' #months )
]

{ #category : 'private' }
FEELMonthsDurationType >> secondsOf: aValue beside: another [
	"A month has no number of seconds, and is compared as it is."

	^ aValue amount
]

{ #category : 'analysis' }
FEELMonthsDurationType >> valueAt: anInteger like: aValue [

	^ FEELMonthsDuration months: anInteger
]
