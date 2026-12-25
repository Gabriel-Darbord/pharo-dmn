"
I am a box with columns and rows. My value is a list with one context for each row.

Instance Variables
	columns: an Array of DMNContextEntry, for their names and types
	rows: an Array with an Array of DMNExpression for each row
"
Class {
	#name : 'DMNRelation',
	#superclass : 'DMNExpression',
	#instVars : [
		'columns',
		'rows'
	],
	#category : 'DMN-Expressions',
	#package : 'DMN',
	#tag : 'Expressions'
}

{ #category : 'accessing' }
DMNRelation class >> kind [

	^ 'relation'
]

{ #category : 'accessing' }
DMNRelation >> addColumn: aDMNContextEntry [

	(columns anySatisfy: [ :each | each name = aDMNContextEntry name ]) ifTrue: [
		self refuse: 'There are two columns ' , aDMNContextEntry name ].
	^ columns add: (self own: aDMNContextEntry)
]

{ #category : 'accessing' }
DMNRelation >> addRow: someDMNExpressions [

	someDMNExpressions size = columns size ifFalse: [
			self refuse: ('Row {1} has {2} cells for {3} columns' format: {
						 (rows size + 1).
						 someDMNExpressions size.
						 columns size }) ].
	someDMNExpressions do: [ :each | self own: each ].
	^ rows add: someDMNExpressions
]

{ #category : 'enumerating' }
DMNRelation >> children [

	^ rows inject: columns asArray into: [ :all :row | all , row ]
]

{ #category : 'accessing' }
DMNRelation >> columns [

	^ columns
]

{ #category : 'private' }
DMNRelation >> contextOf: aRow in: aFEELScope [

	| context |
	context := OrderedDictionary new.
	columns
		with: aRow
		do: [ :column :cell | context at: column name put: (column convert: (cell valueIn: aFEELScope) in: aFEELScope run) ].
	^ context
]

{ #category : 'evaluating' }
DMNRelation >> evaluateIn: aFEELScope [

	^ rows collect: [ :row | self contextOf: row in: aFEELScope ] as: Array
]

{ #category : 'initialization' }
DMNRelation >> initialize [

	super initialize.
	columns := OrderedCollection new.
	rows := OrderedCollection new
]

{ #category : 'accessing' }
DMNRelation >> rows [

	^ rows
]

{ #category : 'private' }
DMNRelation >> typeOfParts [

	^ FEELType listOf: (FEELType contextOf: (columns collect: [ :each | each name -> each type ]))
]
