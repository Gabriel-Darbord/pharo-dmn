"
I say what a decision table answers from the rules that match. My subclasses are the policies of the standard.

	DMNHitPolicy named: 'COLLECT' aggregation: 'SUM'
"
Class {
	#name : 'DMNHitPolicy',
	#superclass : 'Object',
	#category : 'DMN-Tables',
	#package : 'DMN',
	#tag : 'Tables'
}

{ #category : 'testing' }
DMNHitPolicy class >> isAbstract [

	^ self == DMNHitPolicy
]

{ #category : 'accessing' }
DMNHitPolicy class >> letter [
	"What the standard draws in the corner of a table."

	self subclassResponsibility
]

{ #category : 'instance creation' }
DMNHitPolicy class >> named: aString [
	"Answer the policy with the name, or with the letter that the standard draws in a table, or nil."

	^ self withAllSubclasses
		  detect: [ :each | each isAbstract not and: [ each policyName = aString or: [ each letter = aString ] ] ]
		  ifFound: [ :each | each new ]
		  ifNone: [ DMNCollectPolicy withSign: aString ]
]

{ #category : 'accessing' }
DMNHitPolicy class >> policyName [
	"The name in the XML of the standard."

	self subclassResponsibility
]

{ #category : 'converting' }
DMNHitPolicy >> asDMNHitPolicy [

	^ self
]

{ #category : 'analysis' }
DMNHitPolicy >> conflictBetween: aDMNRule and: anotherDMNRule [
	"Say whether it is a fault when both rules match. Answer nil when only a run can tell."

	^ false
]

{ #category : 'testing' }
DMNHitPolicy >> isMultiple [
	"Say whether many rules may give a part of the result."

	^ false
]

{ #category : 'accessing' }
DMNHitPolicy >> letter [

	^ self class letter
]

{ #category : 'private' }
DMNHitPolicy >> list: someMatches [

	^ someMatches size = 1
		  ifTrue: [ 'rule ' , someMatches first number printString ]
		  ifFalse: [
				  'rules {1} and {2}' format: {
						  (', ' join: (someMatches allButLast collect: [ :each | each number printString ])).
						  someMatches last number } ]
]

{ #category : 'accessing' }
DMNHitPolicy >> name [

	^ self class policyName
]

{ #category : 'printing' }
DMNHitPolicy >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self name;
		nextPut: $)
]

{ #category : 'private' }
DMNHitPolicy >> select: aDMNRuleResult [

	aDMNRuleResult select.
	^ aDMNRuleResult value
]

{ #category : 'accessing' }
DMNHitPolicy >> typeOf: aFEELType [
	"Answer the type of a table whose rules answer the given type."

	^ aFEELType
]

{ #category : 'evaluating' }
DMNHitPolicy >> valueOf: someMatches in: aFEELScope [
	"Answer the value of the table from the DMNRuleResult of the rules that match. There is one at least."

	self subclassResponsibility
]
