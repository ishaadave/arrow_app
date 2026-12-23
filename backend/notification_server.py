import threading

import google.auth

from google.auth.transport.requests import AuthorizedSession
from google.cloud import firestore
from google.cloud.firestore_v1.base_query import FieldFilter


# ==========================================
# FIREBASE PROJECT CONFIGURATION
# ==========================================

PROJECT = "arrow-app-9e08d"

URL = (
    f"https://fcm.googleapis.com/v1/"
    f"projects/{PROJECT}/messages:send"
)


# ==========================================
# GOOGLE CLOUD AUTHENTICATION
# ==========================================

credentials, _ = google.auth.default(
    scopes=[
        "https://www.googleapis.com/auth/cloud-platform"
    ]
)


# ==========================================
# FIRESTORE DATABASE CONNECTION
# ==========================================

db = firestore.Client(
    project=PROJECT,
    credentials=credentials
)


# ==========================================
# SEND PUSH NOTIFICATION
# ==========================================

def send(uid, text):

    # Get registered devices

    devices = (
        db.collection("users")
        .document(uid)
        .collection("devices")
    )

    registered = list(devices.stream())

    # Check whether notifications are enabled

    if not registered:

        print(
            "No device registered for this recipient."
        )

        return

    # Create authorized connection

    with AuthorizedSession(credentials) as session:

        for device in registered:

            # Notification JSON payload

            payload = {
                "message": {

                    "fid": device.id,

                    "notification": {
                        "title": "Arrow",
                        "body": text
                    },

                    "data": {
                        "kind": "enquiry"
                    }
                }
            }

            try:

                # Send HTTP POST request to FCM

                response = session.post(
                    URL,
                    json=payload,
                    timeout=15
                )

                # Successful request

                if response.ok:

                    print(
                        "FCM accepted:",
                        text
                    )

                    continue

                # Firebase error handling

                error = response.json().get(
                    "error",
                    {}
                )

                print(
                    "FCM error:",
                    response.status_code,
                    error.get("status")
                )

                # Remove expired registrations

                if any(
                    item.get("errorCode") == "UNREGISTERED"
                    for item in error.get("details", [])
                ):

                    device.reference.delete()

                    print(
                        "Removed an expired device."
                    )

            except Exception as exc:

                print(
                    "Device delivery failed:",
                    type(exc).__name__
                )


# ==========================================
# ENQUIRY NOTIFICATION MANAGEMENT
# ==========================================

def notify(old, new):

    # ======================================
    # 1. NEW ENQUIRY
    # ======================================

    if old is None:

        # Find all owners

        owners = db.collection("staff").where(
            filter=FieldFilter(
                "role",
                "==",
                "owner"
            )
        )

        # Notify owners

        for owner in owners.stream():

            send(
                owner.id,
                "A new enquiry is waiting in your inbox."
            )

        return

    # ======================================
    # 2. RETAILER ASSIGNMENT
    # ======================================

    retailer = new.get("retailerId")

    if retailer and retailer != old.get("retailerId"):

        staff = (
            db.collection("staff")
            .document(retailer)
            .get()
            .to_dict()
            or {}
        )

        # Verify retailer access

        if staff.get("role") == "retailer":

            send(
                retailer,
                "An enquiry has been assigned to you."
            )

    # ======================================
    # 3. CUSTOMER NOTIFICATIONS
    # ======================================

    if (
        new["status"] != old["status"]
        or new["reply"] != old["reply"]
    ):

        # Enquiry completed

        if new["status"] == "Completed":

            text = (
                "Your enquiry has been completed."
            )

        # New reply

        elif new["reply"] != old["reply"]:

            text = (
                "You have a new reply to your enquiry."
            )

        # Status changed

        else:

            text = (
                "Your enquiry status has changed."
            )

        send(
            new["customerId"],
            text
        )


# ==========================================
# STORE PREVIOUS ENQUIRY INFORMATION
# ==========================================

previous = {}

ready = threading.Event()


# ==========================================
# REAL-TIME FIRESTORE LISTENER
# ==========================================

def changed(docs, changes, read_time):

    # Load existing enquiries without sending
    # notifications for old records.

    if not ready.is_set():

        previous.update({
            d.id: d.to_dict()
            for d in docs
        })

        ready.set()

        print(
            "Ready. Create a NEW enquiry now."
        )

        return

    # Process new Firestore changes

    for change in changes:

        doc = change.document

        # Removed enquiry

        if change.type.name == "REMOVED":

            previous.pop(
                doc.id,
                None
            )

            continue

        # Retrieve previous data

        old = previous.get(doc.id)

        # Retrieve updated data

        new = doc.to_dict()

        # Store updated information

        previous[doc.id] = new

        try:

            notify(old, new)

        except Exception as exc:

            print(
                "Enquiry processing failed:",
                type(exc).__name__
            )


# ==========================================
# START NOTIFICATION SERVER
# ==========================================

if __name__ == "__main__":

    print(
        "Connecting to Arrow Firestore..."
    )

    # Listen to enquiries collection

    watch = (
        db.collection("enquiries")
        .on_snapshot(changed)
    )

    try:

        if not ready.wait(30):

            print(
                "Still waiting. Check Google login, "
                "permissions and internet."
            )

        # Keep server running

        threading.Event().wait()

    except KeyboardInterrupt:

        print(
            "Stopping notification sender."
        )

    finally:

        watch.unsubscribe()
