"
I am the policy PRIORITY: the rule whose result stands first in the values of the output counts.
"
Class {
	#name : 'DMNPriorityPolicy',
	#superclass : 'DMNHitPolicy',
	#category : 'DMN-Tables',
	#package : 'DMN',
	#tag : 'Tables'
}

{ #category : 'accessing' }
DMNPriorityPolicy class >> letter [

	^ 'P'
]

{ #category : 'accessing' }
DMNPriorityPolicy class >> policyName [

	^ 'PRIORITY'
]

{ #category : 'private' }
DMNPriorityPolicy >> ranked: someMatches [
	"The first output counts most. Rules with the same results keep their order."

	| ranks |
	ranks := IdentityDictionary new.
	someMatches do: [ :each | ranks at: each put: each ranks ].
	^ someMatches asArray sort: [ :a :b |
			  | first second |
			  first := ranks at: a.
			  second := ranks at: b.
			  (1 to: first size)
				  detect: [ :index | (first at: index) ~= (second at: index) ]
				  ifFound: [ :index | (first at: index) < (second at: index) ]
				  ifNone: [ a number <= b number ] ]
]

{ #category : 'evaluating' }
DMNPriorityPolicy >> valueOf: someMatches in: aFEELScope [

	^ self select: (self ranked: someMatches) first
]
