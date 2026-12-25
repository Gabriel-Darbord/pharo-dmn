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

{ #category : 'operations' }
FEELMonthsDurationType >> is: aValue equalTo: another [

	^ aValue amount = another amount
]

{ #category : 'accessing' }
FEELMonthsDurationType >> name [

	^ 'years and months duration'
]

{ #category : 'accessing' }
FEELMonthsDurationType >> properties [

	^ #( 'years' #years 'months' #months )
]
