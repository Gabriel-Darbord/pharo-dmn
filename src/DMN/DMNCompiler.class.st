"
I read the FEEL texts of a model, with the names that each of them can use. A text that FEEL cannot read does not stop me: I note the problem and give a node that always fails.

Instance Variables
	model: a DMNModel, or nil for a table on its own
	problems: a collection for the FEELProblem that I find
"
Class {
	#name : 'DMNCompiler',
	#superclass : 'Object',
	#instVars : [
		'model',
		'problems'
	],
	#category : 'DMN-Reading',
	#package : 'DMN',
	#tag : 'Reading'
}

{ #category : 'instance creation' }
DMNCompiler class >> model: aDMNModel problems: aCollection [

	^ self new setModel: aDMNModel problems: aCollection
]

{ #category : 'expressions' }
DMNCompiler >> break: aString reason: anotherString in: anElement [
	"Note the problem and answer a node that always fails."

	problems add: ((FEELProblem text: anotherString)
			 place: anElement;
			 yourself).
	^ FEELBrokenNode source: aString reason: anotherString
]

{ #category : 'expressions' }
DMNCompiler >> expressionFor: aString names: aFEELNames in: anElement [

	^ self
		  read: aString
		  names: aFEELNames
		  in: anElement
		  with: [ :parser | parser expression ]
]

{ #category : 'private' }
DMNCompiler >> findTypeNamed: aName for: anElement [

	(aName includes: $<) ifTrue: [ ^ self readType: aName for: anElement ].
	(self itemNamed: aName in: anElement) ifNotNil: [ :item |
		item model compiler.
		^ item type ].
	^ FEELType named: ((aName beginsWith: 'feel:')
			   ifTrue: [ aName allButFirst: 5 ]
			   ifFalse: [ aName ])
]

{ #category : 'types' }
DMNCompiler >> itemNamed: aName in: anElement [
	"Answer the definition of the type, or nil for a type of FEEL. A definition may have the name of the type of FEEL that it builds on."

	| item |
	(aName isNil or: [ model isNil ]) ifTrue: [ ^ nil ].
	item := model itemNamed: aName.
	^ item == anElement ifFalse: [ item ]
]

{ #category : 'private' }
DMNCompiler >> parserOn: aString names: aFEELNames for: anElement [

	^ (FEELParser on: aString names: aFEELNames)
		  typeNames: [ :name | self findTypeNamed: name for: anElement ];
		  yourself
]

{ #category : 'accessing' }
DMNCompiler >> problems [

	^ problems
]

{ #category : 'private' }
DMNCompiler >> read: aString names: aFEELNames in: anElement with: aBlock [
	"A text that is no FEEL is a problem of the model, and gives null in a run."

	^ [ aBlock value: (self parserOn: aString names: aFEELNames for: anElement) ]
		  on: FEELSyntaxError
		  do: [ :error | self break: aString reason: error messageText in: anElement ]
]

{ #category : 'private' }
DMNCompiler >> readType: aString for: anElement [
	"Read a type such as list<number>. Answer nil for what is none."

	^ [ (self parserOn: aString names: FEELNames none for: anElement) type ]
		  on: FEELSyntaxError
		  do: [ nil ]
]

{ #category : 'initialization' }
DMNCompiler >> setModel: aDMNModel problems: aCollection [

	model := aDMNModel.
	problems := aCollection
]

{ #category : 'expressions' }
DMNCompiler >> testsFor: aString in: anElement [
	"Tests of allowed values see no names of the model."

	^ self testsFor: aString names: FEELNames none in: anElement
]

{ #category : 'expressions' }
DMNCompiler >> testsFor: aString names: aFEELNames in: anElement [

	^ self
		  read: aString
		  names: aFEELNames
		  in: anElement
		  with: [ :parser | parser unaryTests ]
]

{ #category : 'types' }
DMNCompiler >> typeNamed: aName in: anElement [
	"No name stands for any value."

	aName ifNil: [ ^ FEELType any ].
	^ (self findTypeNamed: aName for: anElement) ifNil: [ anElement refuse: 'There is no type ' , aName ]
]
