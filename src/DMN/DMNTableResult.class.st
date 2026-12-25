"
I tell what a decision table did in a run: the values of the inputs, the rules that matched, and the result.

	result := table runWith: { 'Age' -> 40 }.
	result matches. ""the rules that match""
	result value.
	result explanation ""all of this as a text""

Instance Variables
	table: a DMNDecisionTable
	inputs: an Array with the value of each input
	rules: an Array of DMNRuleResult
	value: the value of the table
"
Class {
	#name : 'DMNTableResult',
	#superclass : 'Object',
	#instVars : [
		'table',
		'inputs',
		'rules',
		'value'
	],
	#category : 'DMN-Running',
	#package : 'DMN',
	#tag : 'Running'
}

{ #category : 'instance creation' }
DMNTableResult class >> of: aDMNDecisionTable [

	^ self new
		  setTable: aDMNDecisionTable;
		  yourself
]

{ #category : 'evaluating' }
DMNTableResult >> evaluateIn: aFEELScope [

	inputs := table inputs collect: [ :each | each valueIn: aFEELScope ] as: Array.
	rules := table rules
		         collect: [ :each |
				         DMNRuleResult new
					         setRule: each inputs: inputs scope: aFEELScope;
					         yourself ]
		         as: Array.
	value := self matches
		         ifEmpty: [ table defaultIn: aFEELScope ]
		         ifNotEmpty: [ :matches | table hitPolicy valueOf: matches in: aFEELScope ].
	^ value
]

{ #category : 'printing' }
DMNTableResult >> explainOn: aStream indent: anInteger [

	aStream
		tab: anInteger;
		<< 'the table gives ';
		<< (FEELType shortTextOf: value).
	table inputs with: inputs do: [ :input :each |
			aStream
				cr;
				tab: anInteger + 1;
				<< input heading;
				<< ' is ';
				<< (FEELType shortTextOf: each) ].
	rules do: [ :each |
			aStream
				cr;
				tab: anInteger + 1.
			each explainOn: aStream ]
]

{ #category : 'printing' }
DMNTableResult >> explanation [
	"Answer a text with the inputs, every rule and every cell."

	^ String streamContents: [ :stream | self explainOn: stream indent: 0 ]
]

{ #category : 'accessing' }
DMNTableResult >> inputs [
	"The value of each input."

	^ inputs
]

{ #category : 'accessing' }
DMNTableResult >> matchedNumbers [
	"The numbers of the rules that match. The first rule has the number 1."

	^ self matches collect: [ :each | each number ]
]

{ #category : 'accessing' }
DMNTableResult >> matches [
	"The DMNRuleResult of the rules that match."

	^ rules select: [ :each | each isMatch ]
]

{ #category : 'accessing' }
DMNTableResult >> node [
	"The decision or the function that the table is a part of, or nil."

	^ table node
]

{ #category : 'printing' }
DMNTableResult >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: table path;
		nextPut: $)
]

{ #category : 'accessing' }
DMNTableResult >> rules [
	"A DMNRuleResult for each rule."

	^ rules
]

{ #category : 'accessing' }
DMNTableResult >> selected [
	"The DMNRuleResult of the rules that the hit policy took."

	^ rules select: [ :each | each isSelected ]
]

{ #category : 'initialization' }
DMNTableResult >> setTable: aDMNDecisionTable [

	table := aDMNDecisionTable.
	inputs := #(  ).
	rules := #(  )
]

{ #category : 'accessing' }
DMNTableResult >> table [

	^ table
]

{ #category : 'accessing' }
DMNTableResult >> value [

	^ value
]
