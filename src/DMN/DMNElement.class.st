"
I am a part of a model: a decision, a table, a rule, a type. I know the element that holds me, so that a message can say where a problem is.

	(model decisionNamed: 'Approval') path ""'the decision Approval'""

Instance Variables
	id: a String, or nil
	name: a String, or nil for a part without a name
	label, description: a String, or nil
	owner: the DMNElement that holds me, or nil
"
Class {
	#name : 'DMNElement',
	#superclass : 'Object',
	#instVars : [
		'id',
		'name',
		'label',
		'description',
		'owner'
	],
	#category : 'DMN-Model',
	#package : 'DMN',
	#tag : 'Model'
}

{ #category : 'accessing' }
DMNElement class >> kind [

	^ 'element'
]

{ #category : 'enumerating' }
DMNElement >> allElementsDo: aBlock [

	aBlock value: self.
	self children do: [ :each | each allElementsDo: aBlock ]
]

{ #category : 'enumerating' }
DMNElement >> children [
	"The elements right below me."

	^ #(  )
]

{ #category : 'accessing' }
DMNElement >> description [

	^ description
]

{ #category : 'accessing' }
DMNElement >> description: aString [

	description := aString
]

{ #category : 'accessing' }
DMNElement >> id [

	^ id
]

{ #category : 'accessing' }
DMNElement >> id: aString [

	id := aString
]

{ #category : 'testing' }
DMNElement >> isDecisionTable [

	^ false
]

{ #category : 'accessing' }
DMNElement >> kind [
	"What a person calls an element like me."

	^ self class kind
]

{ #category : 'accessing' }
DMNElement >> label [

	^ label
]

{ #category : 'accessing' }
DMNElement >> label: aString [

	label := aString
]

{ #category : 'accessing' }
DMNElement >> model [
	"The model that holds me, or nil."

	^ owner ifNotNil: [ owner model ]
]

{ #category : 'accessing' }
DMNElement >> name [

	^ name
]

{ #category : 'accessing' }
DMNElement >> name: aString [

	name := aString
]

{ #category : 'accessing' }
DMNElement >> node [
	"The decision or the function that I am a part of, or nil."

	^ owner ifNotNil: [ owner node ]
]

{ #category : 'accessing' }
DMNElement >> own: anElement [
	"Take the element as a part of mine, and answer it."

	anElement ifNotNil: [ anElement owner: self ].
	^ anElement
]

{ #category : 'accessing' }
DMNElement >> owner [

	^ owner
]

{ #category : 'accessing' }
DMNElement >> owner: aDMNElement [

	owner := aDMNElement
]

{ #category : 'printing' }
DMNElement >> path [
	"Answer me and the elements around me, without the model."

	^ (owner isNil or: [ owner owner isNil ])
		  ifTrue: [ self title ]
		  ifFalse: [
				  '{1} in {2}' format: {
						  self title.
						  owner path } ]
]

{ #category : 'printing' }
DMNElement >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self title;
		nextPut: $)
]

{ #category : 'errors' }
DMNElement >> refuse: aString [

	^ DMNError signal: aString in: self
]

{ #category : 'errors' }
DMNElement >> refuse: aString format: aCollection [

	^ self refuse: (aString format: aCollection)
]

{ #category : 'accessing' }
DMNElement >> tables [
	"The decision tables that are a part of me."

	| tables |
	tables := OrderedCollection new.
	self allElementsDo: [ :each | each isDecisionTable ifTrue: [ tables add: each ] ].
	^ tables
]

{ #category : 'printing' }
DMNElement >> title [

	name ifNotNil: [
			^ 'the {1} {2}' format: {
					  self kind.
					  name } ].
	id ifNotNil: [
			^ 'the {1} with the id {2}' format: {
					  self kind.
					  id } ].
	^ 'the ' , self kind
]

{ #category : 'printing' }
DMNElement >> writeTextOn: aStream [
	"Only an element with a FEEL text of its own writes something."

	
]
