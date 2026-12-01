
import os
import json
import io

import numpy as np
import tensorflow as tf
from flask import Flask, request, jsonify
from PIL import Image

app = Flask(__name__)

# Load trained CNN model
BASE_DIR = os.path.dirname(os.path.abspath(__file__))

model = tf.keras.models.load_model(
    os.path.join(BASE_DIR, "best_plant_cnn.keras")
)

# Load class names
with open(os.path.join(BASE_DIR, "class_names.json"), "r") as file:
    class_names = json.load(file)

print("CNN Model loaded successfully!")
print(f"Number of classes: {len(class_names)}")


@app.route("/", methods=["GET"])
def home():
    return jsonify({
        "success": True,
        "message": "NABTA Plant Disease API is running"
    })


@app.route("/predict", methods=["POST"])
def predict():

    if "file" not in request.files:
        return jsonify({
            "success": False,
            "error": "No image file provided"
        }), 400

    file = request.files["file"]

    try:
        # Read and preprocess image
        image = Image.open(io.BytesIO(file.read()))
        image = image.convert("RGB")
        image = image.resize((128, 128))

        image_array = np.array(image, dtype=np.float32)
        image_array = image_array / 255.0
        image_array = np.expand_dims(image_array, axis=0)

        # CNN prediction
        predictions = model.predict(image_array, verbose=0)

        predicted_index = int(np.argmax(predictions[0]))
        confidence = float(predictions[0][predicted_index])

        predicted_class = class_names[predicted_index]

        return jsonify({
            "success": True,
            "predicted_class": predicted_class,
            "confidence": round(confidence * 100, 2),
            "class_index": predicted_index
        })

    except Exception as e:
        return jsonify({
            "success": False,
            "error": str(e)
        }), 400


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=False)
