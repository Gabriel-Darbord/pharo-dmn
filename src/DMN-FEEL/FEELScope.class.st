"
I hold the values of the names that a part of an expression can see. A name that I do not hold is looked up in my parent.

	scope := FEELScope run: FEELRun new bindings: { 'x' -> 1 asDecimal } asDictionary.
	scope at: 'x' ifAbsent: [ nil ]

Instance Variables
	run: a FEELRun
	parent: a FEELScope, or nil
	bindings: a dictionary from names to values
"
Class {
	#name : 'FEELScope',
	#superclass : 'Object',
	#instVars : [
		'run',
		'parent',
		'bindings'
	],
	#category : 'DMN-FEEL-Running',
	#package : 'DMN-FEEL',
	#tag : 'Running'
}

{ #category : 'instance creation' }
FEELScope class >> run: aFEELRun [

	^ self run: aFEELRun bindings: Dictionary new
]

{ #category : 'instance creation' }
FEELScope class >> run: aFEELRun bindings: aDictionary [

	^ self new setRun: aFEELRun parent: nil bindings: aDictionary
]

{ #category : 'accessing' }
FEELScope >> at: aName ifAbsent: aBlock [

	^ bindings
		  at: aName
		  ifAbsent: [
		  parent ifNil: [ (FEELLibrary functionNamed: aName) ifNil: aBlock ] ifNotNil: [ parent at: aName ifAbsent: aBlock ] ]
]

{ #category : 'accessing' }
FEELScope >> at: aName put: aValue [

	^ bindings at: aName put: aValue
]

{ #category : 'nesting' }
FEELScope >> inner: aDictionary [
	"Answer a scope inside of me. Its names hide mine."

	^ FEELScope new setRun: run parent: self bindings: aDictionary
]

{ #category : 'accessing' }
FEELScope >> run [

	^ run
]

{ #category : 'initialization' }
FEELScope >> setRun: aFEELRun parent: aFEELScope bindings: aDictionary [

	run := aFEELRun.
	parent := aFEELScope.
	bindings := aDictionary
]

{ #category : 'nesting' }
FEELScope >> with: aName value: aValue [

	| values |
	values := Dictionary new: 1.
	values at: aName put: aValue.
	^ self inner: values
]
