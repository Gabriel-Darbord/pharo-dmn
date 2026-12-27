"
I am the type of a DMNItemDefinition, for FEEL. I act as the type that I build on, and I refuse a value that the definition does not allow.

	(model itemNamed: 'tRisk') type coerce: 'low'

Instance Variables
	name: a String
	base: a FEELType, or a block that answers it. The block lets a type have members of the type itself
	tests: the FEELUnaryTests that a value must pass
"
Class {
	#name : 'DMNItemType',
	#superclass : 'FEELType',
	#instVars : [
		'name',
		'base',
		'tests'
	],
	#category : 'DMN-Model',
	#package : 'DMN',
	#tag : 'Model'
}

{ #category : 'instance creation' }
DMNItemType class >> name: aString base: aBlock [
	"The block answers the type that stands behind the name."

	^ self new setName: aString base: aBlock
]

{ #category : 'comparing' }
DMNItemType >> = anObject [

	^ self == anObject
]

{ #category : 'testing' }
DMNItemType >> accepts: aValue [

	^ self base accepts: aValue
]

{ #category : 'initialization' }
DMNItemType >> addTests: aFEELUnaryTests [

	tests add: aFEELUnaryTests
]

{ #category : 'analysis' }
DMNItemType >> allTests [

	^ tests asArray , self base allTests
]

{ #category : 'accessing' }
DMNItemType >> base [

	base isBlock ifTrue: [ base := base value ].
	^ base
]

{ #category : 'private' }
DMNItemType >> check: aValue with: aFEELUnaryTests in: aFEELRun [

	(aFEELUnaryTests does: aValue matchIn: (FEELScope run: (aFEELRun ifNil: [ FEELRun new ]))) == true ifTrue: [ ^ self ].
	FEELFailure signal: ('{1} is not one of the values that {2} allows: {3}' format: {
				 (FEELType shortTextOf: aValue).
				 name.
				 (aFEELUnaryTests text truncateTo: 100) })
]

{ #category : 'converting' }
DMNItemType >> coerce: aValue in: aFEELRun [

	| value |
	value := self base coerce: aValue in: aFEELRun.
	value ifNil: [ ^ nil ].
	tests do: [ :each | self check: value with: each in: aFEELRun ].
	^ value
]

{ #category : 'testing' }
DMNItemType >> conformsTo: aType [

	^ self base conformsTo: aType
]

{ #category : 'accessing' }
DMNItemType >> elementType [

	^ self base elementType
]

{ #category : 'comparing' }
DMNItemType >> hash [

	^ self identityHash
]

{ #category : 'testing' }
DMNItemType >> includes: aValue [
	"The operator instance of does not look at the allowed values."

	^ self base includes: aValue
]

{ #category : 'testing' }
DMNItemType >> isAny [

	^ self base isAny
]

{ #category : 'testing' }
DMNItemType >> isDuration [

	^ self base isDuration
]

{ #category : 'testing' }
DMNItemType >> isFunction [

	^ self base isFunction
]

{ #category : 'testing' }
DMNItemType >> isList [

	^ self base isList
]

{ #category : 'testing' }
DMNItemType >> isTemporal [

	^ self base isTemporal
]

{ #category : 'accessing' }
DMNItemType >> memberNames [

	^ self base memberNames
]

{ #category : 'accessing' }
DMNItemType >> memberTypeAt: aName [

	^ self base memberTypeAt: aName
]

{ #category : 'accessing' }
DMNItemType >> name [

	^ name
]

{ #category : 'accessing' }
DMNItemType >> resultType [

	^ self base resultType
]

{ #category : 'initialization' }
DMNItemType >> setName: aString base: anObject [

	name := aString.
	base := anObject.
	tests := OrderedCollection new
]

{ #category : 'accessing' }
DMNItemType >> structure [

	^ self base structure
]

{ #category : 'accessing' }
DMNItemType >> tests [
	"The FEELUnaryTests that a value must pass."

	^ tests
]
