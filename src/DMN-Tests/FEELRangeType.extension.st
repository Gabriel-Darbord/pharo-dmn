Extension { #name : 'FEELRangeType' }

{ #category : '*DMN-Tests' }
FEELRangeType >> judge: aValue on: aStream [

	aStream nextPut: (aValue startIncluded
			 ifTrue: [ $[ ]
			 ifFalse: [ $( ]).
	aValue start feelType judge: aValue start on: aStream.
	aStream << '..'.
	aValue end feelType judge: aValue end on: aStream.
	aStream nextPut: (aValue endIncluded
			 ifTrue: [ $] ]
			 ifFalse: [ $) ])
]
