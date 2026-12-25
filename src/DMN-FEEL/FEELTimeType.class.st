"
I am the type of a FEELTime.

	FEELType time add: (FEELDaysDuration seconds: 60) to: FEELTime midnight ""00:01:00""
"
Class {
	#name : 'FEELTimeType',
	#superclass : 'FEELTemporalType',
	#category : 'DMN-FEEL-Types',
	#package : 'DMN-FEEL',
	#tag : 'Types'
}

{ #category : 'testing' }
FEELTimeType >> isComparable: aValue with: another [

	^ (self includes: another) and: [ aValue zone isNil = another zone isNil ]
]

{ #category : 'private' }
FEELTimeType >> move: aValue byMonths: anInteger [

	^ self noResultOf: 'add' with: aValue and: (FEELMonthsDuration months: anInteger)
]

{ #category : 'accessing' }
FEELTimeType >> name [

	^ 'time'
]

{ #category : 'accessing' }
FEELTimeType >> properties [

	^ #( 'hour' #hour 'minute' #minute 'second' #second 'time offset' #timeOffset 'timezone' #timezone )
]
