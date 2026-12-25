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

{ #category : 'accessing' }
FEELDaysDurationType >> name [

	^ 'days and time duration'
]

{ #category : 'accessing' }
FEELDaysDurationType >> properties [

	^ #( 'days' #days 'hours' #hours 'minutes' #minutes 'seconds' #seconds )
]
