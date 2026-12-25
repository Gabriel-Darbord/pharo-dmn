"
I test how objects of Pharo become values of FEEL, and the values themselves.
"
Class {
	#name : 'FEELValuesTest',
	#superclass : 'FEELTestCase',
	#category : 'DMN-Tests-FEEL',
	#package : 'DMN-Tests',
	#tag : 'FEEL'
}

{ #category : 'tests' }
FEELValuesTest >> testADateComesBackToPharo [

	self assert: (FEEL evaluate: '@"2024-02-03T10:00:00Z"') asDateAndTime equals: (DateAndTime
			 year: 2024
			 month: 2
			 day: 3
			 hour: 10
			 minute: 0
			 second: 0
			 offset: 0 minutes)
]

{ #category : 'tests' }
FEELValuesTest >> testAnObjectWithoutAFormIsRefused [
	"FEEL sends no message to an object of the image."

	self should: [ FEEL evaluate: 'x' with: { ('x' -> Object new) } ] raise: FEELException
]

{ #category : 'tests' }
FEELValuesTest >> testCollectionsBecomeListsAndContexts [

	self assert: (OrderedCollection with: 1 with: 'a') asFEELValue equals: {
			1 asDecimal.
			'a' }.
	self assert: (Dictionary with: #age -> 3) asFEELValue keys asArray equals: #( 'age' )
]

{ #category : 'tests' }
FEELValuesTest >> testDatesAndTimes [

	self assert: (FEELType textOf: (Date year: 2024 month: 2 day: 3) asFEELValue) equals: '2024-02-03'.
	self assert: (FEELType textOf: (Time hour: 1 minute: 2 second: 3) asFEELValue) equals: '01:02:03'.
	self assert: (FEELType textOf: 90 minutes asFEELValue) equals: 'PT1H30M'
]

{ #category : 'tests' }
FEELValuesTest >> testFloatsWithoutAValueAreRefused [

	self should: [ Float nan asFEELValue ] raise: FEELException.
	self should: [ Float infinity asFEELValue ] raise: FEELException
]

{ #category : 'tests' }
FEELValuesTest >> testNumbersBecomeDecimals [

	self assert: (1 / 3) asFEELValue equals: (Decimal fromString: '0.3333333333333333333333333333333333').
	self assert: 0.1 asFEELValue equals: (Decimal fromString: '0.1').
	self assert: 7 asFEELValue equals: 7 asDecimal
]

{ #category : 'tests' }
FEELValuesTest >> testZonesKeepTheSummerTime [

	self assert: (FEEL evaluate: 'string(date and time("2024-07-01T12:00:00@Europe/Paris").time offset)') equals: 'PT2H'.
	self assert: (FEEL evaluate: 'string(date and time("2024-01-01T12:00:00@Europe/Paris").time offset)') equals: 'PT1H'
]
