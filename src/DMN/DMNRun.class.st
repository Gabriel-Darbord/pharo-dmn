"
I run a model with one set of inputs. I keep the value of each decision, what each table did, and the problems.

	run := model runWith: { 'Age' -> 30 }.
	run valueOf: 'Approval'.
	run tablesOf: 'Approval'.
	run problems

A decision runs when somebody asks for its value, and only once.

Instance Variables
	model: a DMNModel
	inputs: a Dictionary from DMNNode to the values that the caller gave
	values: a Dictionary from DMNNode to the values that I have found
	tables: an OrderedCollection of DMNTableResult
"
Class {
	#name : 'DMNRun',
	#superclass : 'FEELRun',
	#instVars : [
		'model',
		'inputs',
		'values',
		'tables'
	],
	#category : 'DMN-Running',
	#package : 'DMN',
	#tag : 'Running'
}

{ #category : 'instance creation' }
DMNRun class >> model: aDMNModel [

	^ self new
		  setModel: aDMNModel;
		  yourself
]

{ #category : 'tables' }
DMNRun >> addTable: aDMNTableResult [
	"Keep the first ones: a table in a large loop runs again and again."

	tables size < 1000 ifTrue: [ tables add: aDMNTableResult ]
]

{ #category : 'accessing' }
DMNRun >> at: aName put: anObject [
	"Give a value to input data. A value for a decision takes the place of its own value."

	^ self atNode: (model informationNamed: aName) put: anObject
]

{ #category : 'inputs' }
DMNRun >> atAll: aDictionary [
	"The dictionary, or a collection of associations, goes from names to values."

	(aDictionary as: Dictionary) keysAndValuesDo: [ :name :value | self at: name put: value ]
]

{ #category : 'accessing' }
DMNRun >> atNode: aDMNNode put: anObject [
	"The node may be one of an imported model. All that ran before is forgotten."

	values removeAll.
	tables removeAll.
	problems removeAll.
	inputs at: aDMNNode put: (self feelValueOf: anObject).
	^ anObject
]

{ #category : 'accessing' }
DMNRun >> call: aName with: someValues [
	"Call a business knowledge model or a decision service. Give the values in the order of the parameters, or a dictionary from their names."

	| function |
	function := self valueOf: aName.
	function feelType isFunction ifFalse: [ ^ nil ].
	^ self within: (model nodeNamed: aName) do: [
			  [
				  someValues isDictionary
					  ifTrue: [ function valueWithArguments: (self feelValueOf: someValues values) names: someValues keys in: self ]
					  ifFalse: [ function valueWithArguments: (self feelValueOf: someValues) in: self ] ]
				  on: FEELFailure , ArithmeticError
				  do: [ :failure |
						  self addProblem: (FEELProblem text: failure messageText).
						  nil ] ]
]

{ #category : 'private' }
DMNRun >> findValueOf: aDMNNode [

	^ inputs at: aDMNNode ifPresent: [ :value | aDMNNode convert: value in: self ] ifAbsent: [ aDMNNode valueIn: self ]
]

{ #category : 'accessing' }
DMNRun >> hasValueOf: aDMNNode [
	"Say whether the node ran, or was given."

	^ values includesKey: aDMNNode
]

{ #category : 'initialization' }
DMNRun >> initialize [

	super initialize.
	inputs := IdentityDictionary new.
	values := IdentityDictionary new.
	tables := OrderedCollection new
]

{ #category : 'accessing' }
DMNRun >> model [

	^ model
]

{ #category : 'accessing' }
DMNRun >> resultOf: aName [
	"Answer a DMNNodeResult, which tells why the node has its value."

	^ self resultOfNode: (model nodeNamed: aName)
]

{ #category : 'accessing' }
DMNRun >> resultOfNode: aDMNNode [

	^ DMNNodeResult new
		  setNode: aDMNNode run: self;
		  yourself
]

{ #category : 'initialization' }
DMNRun >> setModel: aDMNModel [

	model := aDMNModel
]

{ #category : 'tables' }
DMNRun >> tables [
	"Answer a DMNTableResult for each table that ran, in the order of the run."

	^ tables
]

{ #category : 'accessing' }
DMNRun >> tablesOf: aName [
	"The results of the tables that are a part of the decision or of the function with this name."

	^ (self resultOf: aName) tables
]

{ #category : 'accessing' }
DMNRun >> valueOf: aName [
	"Answer the value of the decision or of the input with this name."

	^ self valueOfNode: (model nodeNamed: aName)
]

{ #category : 'accessing' }
DMNRun >> valueOfNode: aDMNNode [

	^ values at: aDMNNode ifAbsentPut: [ self within: aDMNNode do: [ self nested: [ self findValueOf: aDMNNode ] ] ]
]

{ #category : 'accessing' }
DMNRun >> values [
	"Run all decisions of the model, and answer their values by their names."

	| all |
	all := OrderedDictionary new.
	model decisions do: [ :each | all at: each name put: (self valueOfNode: each) ].
	^ all
]

{ #category : 'private' }
DMNRun >> withValues: aDictionary do: aBlock [
	"Run the block with a set of values of its own, for a decision service. The values that the caller of the run gave are out of reach."

	| outerValues outerInputs |
	outerValues := values.
	outerInputs := inputs.
	values := aDictionary.
	inputs := IdentityDictionary new.
	^ aBlock ensure: [
			  values := outerValues.
			  inputs := outerInputs ]
]
