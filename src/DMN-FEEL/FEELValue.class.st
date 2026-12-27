"
I am the superclass of the values of FEEL that Pharo has no class for: dates, times, durations, ranges and functions. My instances do not change.

The other values are objects of Pharo: a Decimal, a String, a Boolean, nil, an Array for a list and an OrderedDictionary for a context. All of them answer the messages of the protocol *DMN-FEEL, such as feelEquals: and feelType.

	(FEEL evaluate: 'date(""2026-02-28"") + duration(""P1D"")') printString ""'2026-03-01'""
"
Class {
	#name : 'FEELValue',
	#superclass : 'Object',
	#category : 'DMN-FEEL-Values',
	#package : 'DMN-FEEL',
	#tag : 'Values'
}

{ #category : 'converting' }
FEELValue >> asFEELValue [

	^ self
]

{ #category : 'printing' }
FEELValue >> feelPrintOn: aStream [
	"Write the text that the function string() of FEEL answers."

	self subclassResponsibility
]

{ #category : 'printing' }
FEELValue >> printOn: aStream [

	self feelPrintOn: aStream
]
