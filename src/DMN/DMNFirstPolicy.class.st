"
I am the policy FIRST: the first rule that matches counts.
"
Class {
	#name : 'DMNFirstPolicy',
	#superclass : 'DMNHitPolicy',
	#category : 'DMN-Tables',
	#package : 'DMN',
	#tag : 'Tables'
}

{ #category : 'accessing' }
DMNFirstPolicy class >> letter [

	^ 'F'
]

{ #category : 'accessing' }
DMNFirstPolicy class >> policyName [

	^ 'FIRST'
]

{ #category : 'evaluating' }
DMNFirstPolicy >> valueOf: someMatches in: aFEELScope [
	"The other rules are not asked for their results: one of them may call this table again."

	^ self select: someMatches first
]
