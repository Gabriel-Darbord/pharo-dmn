"
I am the policy COLLECT: all rules that match give a list, or one number that sums it up.

Instance Variables
	aggregation: 'SUM', 'COUNT', 'MIN', 'MAX', or nil for the list
"
Class {
	#name : 'DMNCollectPolicy',
	#superclass : 'DMNRuleOrderPolicy',
	#instVars : [
		'aggregation'
	],
	#category : 'DMN-Tables',
	#package : 'DMN',
	#tag : 'Tables'
}

{ #category : 'instance creation' }
DMNCollectPolicy class >> aggregation: aString [
	"Answer nil when there is no such aggregation."

	^ (self signs includesKey: aString) ifTrue: [
			  self new
				  aggregation: aString;
				  yourself ]
]

{ #category : 'accessing' }
DMNCollectPolicy class >> letter [

	^ 'C'
]

{ #category : 'accessing' }
DMNCollectPolicy class >> policyName [

	^ 'COLLECT'
]

{ #category : 'accessing' }
DMNCollectPolicy class >> signs [
	"The aggregations, and what the standard draws for them behind the letter."

	^ {
		  ('SUM' -> '+').
		  ('COUNT' -> '#').
		  ('MIN' -> '<').
		  ('MAX' -> '>') } asDictionary
]

{ #category : 'instance creation' }
DMNCollectPolicy class >> withSign: aString [
	"Read a text such as C+, or COLLECT SUM. Answer nil for another text."

	self signs keysAndValuesDo: [ :name :sign |
			(aString = (self letter , sign) or: [
					 aString = ('{1} {2}' format: {
							  self policyName.
							  name }) ]) ifTrue: [ ^ self aggregation: name ] ].
	^ nil
]

{ #category : 'accessing' }
DMNCollectPolicy >> aggregation [

	^ aggregation
]

{ #category : 'accessing' }
DMNCollectPolicy >> aggregation: aString [

	aggregation := aString
]

{ #category : 'testing' }
DMNCollectPolicy >> isMultiple [

	^ aggregation isNil
]

{ #category : 'accessing' }
DMNCollectPolicy >> letter [

	^ aggregation ifNil: [ super letter ] ifNotNil: [ super letter , (self class signs at: aggregation) ]
]

{ #category : 'accessing' }
DMNCollectPolicy >> name [

	^ aggregation ifNil: [ super name ] ifNotNil: [
			  '{1} {2}' format: {
					  super name.
					  aggregation } ]
]

{ #category : 'accessing' }
DMNCollectPolicy >> typeOf: aFEELType [

	aggregation ifNil: [ ^ super typeOf: aFEELType ].
	^ aggregation = 'COUNT'
		  ifTrue: [ FEELType number ]
		  ifFalse: [ aFEELType ]
]

{ #category : 'evaluating' }
DMNCollectPolicy >> valueOf: someMatches in: aFEELScope [

	| values |
	values := super valueOf: someMatches in: aFEELScope.
	aggregation ifNil: [ ^ values ].
	^ (FEELLibrary functionNamed: aggregation asLowercase) valueWithArguments: { values } in: aFEELScope run
]
